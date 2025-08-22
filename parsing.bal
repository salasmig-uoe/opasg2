import ballerina/log;
import ballerina/data.xmldata;
import ballerina/xmldata as xmlConversion;

// Removes standard XML header: <?xml version="1.0" encoding="utf-8"?>
public function stripXMLHeader(string xmlString) returns string {
    string:RegExp declPattern = re `<\?xml\s+.*?\?>`;
    string cleanedXml = declPattern.replaceAll(xmlString, "");
    return cleanedXml;
}

// Takes in the string, strips the xml header, then for each assignment G_1
// converts to HRperson and filters by PROCESS_TO_EOPAS == "TRUE".
public function processXMLmessage(string xmlString) returns HRperson[]|error {
    HRperson[] people = [];
    string cleanedXml = stripXMLHeader(xmlString);
    xml|error parsedXML = xml:fromString(cleanedXml);

    if parsedXML is xml {
        xmlns "http://wso2.ed.ac.uk" as ednms;
        xmlns "http://schemas.xmlsoap.org/soap/envelope/" as soapenv;

        xml personFragment = parsedXML/<soapenv:Body>/<ednms:hcmData>/<ednms:DATA_DS>/<ednms:G_1>;

        foreach var p in personFragment {
            HRperson personImport = check xmldata:parseAsType(p, { allowDataProjection: true }, HRperson);
            if personImport.PROCESS_TO_EOPAS == "TRUE" {
                people.push(personImport);
            }
        }
    } else {
        log:printError(parsedXML.toString());
    }
    return people;
}

# Parses the output messages back from eopas.
#
# + soapmessage - The XML Soap messages
# + return - boolean if successful
public function processOutput(xml soapmessage) returns error|boolean{
    //Set the namespace
    xmlns "http://www.warwickicsystems.com/Genohsis/" as warricknms;
    xmlns "urn:schemas-microsoft-com:xml-diffgram-v1" as diffgr;
    xmlns "urn:schemas-microsoft-com:xml-msdata" as msdata;
    xmlns "http://schemas.xmlsoap.org/soap/envelope/" as soap;
    xml messageRoot;
    xml returnValue;
    
    messageRoot = soapmessage/<soap:Body>/<warricknms:importPersonnelResponse|warricknms:importAssignEmploymentRoleResponse>/<warricknms:importPersonnelResult|warricknms:importAssignEmploymentRoleResult>;
    returnValue = messageRoot/<warricknms:ReturnCode>;

    log:printInfo(returnValue.toString());
    json? jsonValue = check xmlConversion:toJson(messageRoot);
    match returnValue.data() {
        "0" => {
            log:printInfo("LOG-EOPAS -  POST Call Successful");
            return true;
        }
        _ => {
            log:printInfo("LOG-EOPAS- Import contains errors");
            log:printInfo(jsonValue.toString());
            log:printInfo((messageRoot/<warricknms:ReturnCode>).toString());
            log:printInfo((messageRoot/<warricknms:ReturnMessage>).toString());
            log:printInfo((messageRoot/<warricknms:ReturnCode>).toString());
            log:printInfo((messageRoot/<warricknms:ReturnMessage>).toString());
            log:printInfo((messageRoot/<warricknms:RecordsCreated>).toString());
            log:printInfo((messageRoot/<warricknms:RecordsUpdated>).toString());
            log:printInfo((messageRoot/<warricknms:RecordsRejected>).toString());
            
            xml eachErrorRow = messageRoot/<warricknms:Data>/<diffgr:diffgram>/<DocumentElement>/<AssignEmploymentRole|Personnel>;
            foreach xml errorRow in eachErrorRow {
                if !((errorRow/<RecordStatus>).toString().includes("OK -")){
                    log:printInfo("--- START: failed record ---");
                    log:printInfo((errorRow/<RecordStatus>).toString());
                    log:printInfo((errorRow/<PersonnelReference>).toString());
                    log:printInfo((errorRow/<ImportRowIndex>).toString());
                    log:printInfo("--- END: failed record ---");
                }
            }
            return false;
        }
    }
}