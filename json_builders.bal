import ballerina/io;

xmlns "http://schemas.xmlsoap.org/soap/envelope/" as s;
xmlns "http://www.warwickicsystems.com/Genohsis/" as g;
xmlns "urn:schemas-microsoft-com:xml-diffgram-v1" as diffgr;

public function xml_from_file(string filePath) returns json|error? {
    string content = check io:fileReadString(filePath);
    // If transform may fail, use `check transform(content);`
    var result = transform(content);
    return result;
}

function transform(string content) returns json|error {
    var parsed = xml:fromString(content);
    if parsed is xml {
        var json_obj = toPersonnelJson(parsed);
        if json_obj is json {
            io:println("Transformed JSON:", json_obj.toJsonString());
            return json_obj;
        } else if json_obj is error {
            io:println("Transformation error", json_obj);
            return json_obj;
        }
    } else if parsed is error {
        io:println("XML Parsing failed:", parsed);
        return parsed;
    }
}

function toPersonnelJson(xml soap) returns json|error {
    xml body = check pick(soap/<s:Body>, soap/<Body>);
    xml ip = check pick(body/<g:importPersonnel>, body/<importPersonnel>);
    string dataImportName = check getText(check pick(ip/<g:DataImportName>, ip/<DataImportName>), defaultVal = "");
    xml pData = check pick(ip/<g:PersonnelData>, ip/<PersonnelData>);
    xml df = check pick(pData/<diffgr:diffgram>, pData/<diffgram>);
    xml personnelNodes = df/<DocumentElement>/<Personnel>;

    PersonForJson[] people = [];
    foreach xml p in personnelNodes {
        var PersonnelReference = getText(p/<PersonnelReference>, defaultVal = "");
        var FamilyName = getText(p/<FamilyName>, defaultVal = "");
        var GivenName = getText(p/<GivenName>, defaultVal = "");
        var Title = getText(p/<Title>);
        var PersonalEmailAddress = getText(p/<PersonalEmailAddress>);
        var EmploymentStatus = getText(p/<EmploymentStatus>);
        var DateOfBirth = getText(p/<DateOfBirth>);
        var NationalInsuranceNumber = getText(p/<NationalInsuranceNumber>);
        var EmploymentTerminationDate = getText(p/<EmploymentTerminationDate>);

        if (PersonnelReference is error || FamilyName is error || GivenName is error) {
            return error("Error in text conversion "
                + (PersonnelReference is error ? PersonnelReference.message() : "")
                + (FamilyName is error ? FamilyName.message() : "")
                + (GivenName is error ? GivenName.message() : ""));
        }

        boolean? PortalShowHelpOnStartUp = getBool(p/<PortalShowHelpOnStartUp>);
        boolean? SuspendPortalAccess = getBool(p/<SuspendPortalAccess>);

        PersonForJson person = {
            PersonnelReference: PersonnelReference,
            FamilyName: FamilyName,
            GivenName: GivenName,
            Title: Title is error ? "" : Title,
            PersonalEmailAddress: PersonalEmailAddress is error ? "" : PersonalEmailAddress,
            EmploymentStatus: EmploymentStatus is error ? "" : EmploymentStatus,
            DateOfBirth: DateOfBirth is error ? "" : DateOfBirth,
            NationalInsuranceNumber: NationalInsuranceNumber is error ? "" : NationalInsuranceNumber,
            EmploymentTerminationDate: EmploymentTerminationDate is error ? "" : EmploymentTerminationDate,
            PortalShowHelpOnStartUp: PortalShowHelpOnStartUp,
            SuspendPortalAccess: SuspendPortalAccess
        };
        people.push(person);
    }

    return <json>{
        DataImportName: dataImportName,
        Personnel: people.toJson()
    };
}

function pick(xml... nodes) returns xml|error {
    foreach xml x in nodes {
        if xml:length(x) == 0 {
            continue;
        }
        return x;
    }
    return error("Expected element not found in any of the alternative paths");
}

function getText(xml x, string? defaultVal = ()) returns string|error {
    // Empty XML sequence?
    if x.length() == 0 {
        return defaultVal ?: error("Expected element but was empty sequence");
    }

    // If it's an element, examine its children
    xml content = x is xml:Element ? x.children() : x;

    // Accept only a single text node as a "simple text value"
    if content is xml:Text {
        return content.toString().trim();
    }

    return defaultVal ?: error("Element does not have a simple text value");
}


function getBool(xml x) returns boolean? {
    string|error s = getText(x, defaultVal = ());
    if s is string {
        string t = s.toLowerAscii();
        if t == "true" {
            return true;
        } else if t == "false" {
            return false;
        }
    }
    return ();
}


# This function creates an JSON array object from a table of HRperson records. 
# + people - A table of HRperson records.parameter description
# + return - JSON array representing personnel data.
public function buildPersonelJSON(table<HRperson> people) returns json|error {
    json[] personnel = [];
    foreach HRperson item in people {
        json personJson = check person_json(item);
        personnel.push(personJson);
    }
    return personnel;
}

// Convert a single HRperson record to a JSON object.
function person_json(HRperson person) returns json|error {
    json person_json_obj = {
        "Reference": person.PERSON_NUMBER,
        "NationalInsuranceNumber": person.NI_NUMBER,
        "GivenName": person.FIRST_NAME,
        "FamilyName": person.LAST_NAME,
        "DateOfBirth": person.DATE_OF_BIRTH,
        "BirthSex.Description": "",
        "TelephoneNumbers.Value_6": person.WORK_PHONE_NO,
        "EmailAddresses.Value_7": person.WORK_EMAIL_ADDRESS,
        "TerminationDate": person.PPOS_ACT_TERM_DATE
    };
    return person_json_obj;
}

# This function creates an JSON array object from a table of HRperson records. 
# + people - A table of HRperson records.parameter description
# + return - JSON array representing employee roles data.
public function buildAssignEmployableJSON(table<HRperson> people) returns json|error {
    json[] roles = [];
    foreach HRperson item in people {
        json personJson = check role_json(item);
        roles.push(personJson);
    }
    return roles;
}

// Extract the role data from a single HRperson record and convert it to a JSON object
function role_json(HRperson person) returns json|error {
    json role_json_obj = {
        "Reference": person.PERSON_NUMBER,
        "EmploymentRoles.JobTitle.Description_1": person.JOB_TITLE,
        "EmploymentRoles.StartDate_2": person.ASG_START_DATE,
        "EmploymentRoles.EndDate_3": person.ASG_END_DATE,
        "EmploymentRoles.Location_4": person.L1_DEPT_NAME,
        "EmploymentRoles.Location_5": person.L3_DEPT_NAME,
        "EmploymentRoles.Location_6": person.DEPT_NAME,
        "EmploymentRoles.Location_7": person.L4_DEPT_NAME,
        "EmploymentRoles.Location_8": ""
    };
    return role_json_obj;
}
