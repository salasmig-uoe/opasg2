import ballerina/io;
import ballerina/log;

// Converts ISO Dates to the form used in EOPAS (YYYY-MM-DD)
public function convertDatetoString(string formattedDate) returns string {
    return formattedDate.substring(0, 10);
}

// # Personnel fragment for one person
// # This function generates an XML fragment for a single HRperson record, representing personnel data.
// # It checks for non-empty fields in the HRperson record and adds XML elements accordingly.
// #
// # + personImport - The HRperson record to generate the XML fragment from.
// # + index - The index of HRperson in the original table. Used for generating unique identifiers in the XML fragment.
// # + return - XML - The XML fragment representing personnel data for the given HRperson.
// public function personelFragement(HRperson personImport, int index) returns xml {
//     xmlns "urn:schemas-microsoft-com:xml-diffgram-v1" as diffgr;
//     xmlns "urn:schemas-microsoft-com:xml-msdata" as msdata;

//     xml optionalFields = xml ``;
//     if personImport.PPOS_ACT_TERM_DATE != "" {
//         optionalFields = optionalFields + xml `<EmploymentTerminationDate>${convertDatetoString(personImport.PPOS_ACT_TERM_DATE)}</EmploymentTerminationDate>`;
//     }
//     if personImport.DATE_OF_BIRTH != "" {
//         optionalFields = optionalFields + xml `<DateOfBirth>${convertDatetoString(personImport.DATE_OF_BIRTH)}</DateOfBirth>`;
//     }
//     if personImport.NI_NUMBER != "" {
//         optionalFields = optionalFields + xml `<NationalInsuranceNumber>${personImport.NI_NUMBER}</NationalInsuranceNumber>`;
//     }

//     xml personelF = xml `
//         <Personnel diffgr:hasChanges="inserted" diffgr:id="Personnel${index.toString()}" msdata:rowOrder="${index.toString()}">
//             <PersonnelReference>${personImport.PERSON_NUMBER}</PersonnelReference>
//             <FamilyName>${personImport.LAST_NAME}</FamilyName>
//             <GivenName>${personImport.FIRST_NAME}</GivenName>
//             <Title>${personImport.TITLE}</Title>
//             <PersonalEmailAddress>${personImport.WORK_EMAIL_ADDRESS}</PersonalEmailAddress>
//             <EmploymentStatus>${personImport.EOPAS_EMP_STATUS}</EmploymentStatus>
//             ${optionalFields}
//             <PortalShowHelpOnStartUp>true</PortalShowHelpOnStartUp>
//             <SuspendPortalAccess>false</SuspendPortalAccess>
//         </Personnel>`;
//     return personelF;
// }

// # Personnel SOAP wrapper
// # This function takes a personnel XML fragment and wraps it within a SOAP envelope.
// #
// # + personelFragment - XML fragment representing personnel data.
// # + return - XML - The fully constructed SOAP envelope containing the personnel data.
// public function personelWrapper(xml personelFragment) returns xml {
//     xml f = xml `
//         <s:Envelope xmlns:s="http://schemas.xmlsoap.org/soap/envelope/">
//             <s:Body xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance">
//                 <importPersonnel xmlns="http://www.warwickicsystems.com/Genohsis/">
//                     <DataImportName>Personnel Import</DataImportName>
//                     <PersonnelData>
//                         <diffgr:diffgram xmlns:diffgr="urn:schemas-microsoft-com:xml-diffgram-v1" xmlns:msdata="urn:schemas-microsoft-com:xml-msdata">
//                             <DocumentElement xmlns="">
//                                 ${personelFragment}
//                             </DocumentElement>
//                         </diffgr:diffgram>
//                     </PersonnelData>
//                 </importPersonnel>
//             </s:Body>
//         </s:Envelope>`;
//     return f;
// }

// # Assignment fragment for one person/assignment
// # This function creates a XML fragment for a given HRperson record.
// # The XML fragment represents an 'assignable employment role' for the given HRperson.
// #
// # + personImport - The `HRperson` record to generate a XML fragment for.
// # + index - The index of the HRperson in the original table which is used for generating unique identifiers in the XML fragment.
// #  + return - XML - The XML fragment representing the 'assignable employment role' for the given `HRperson`.
// public function assignEmployableRoleFragement(HRperson personImport, int index) returns xml {
//     xmlns "urn:schemas-microsoft-com:xml-diffgram-v1" as diffgr;
//     xmlns "urn:schemas-microsoft-com:xml-msdata" as msdata;

//     xml optionalFields = xml ``;
//     if personImport.ASG_START_DATE != "" {
//         optionalFields = optionalFields + xml `<StartDate>${convertDatetoString(personImport.ASG_START_DATE)}</StartDate>`;
//     }
//     if personImport.ASG_END_DATE != "" {
//         optionalFields = optionalFields + xml `<EndDate>${convertDatetoString(personImport.ASG_END_DATE)}</EndDate>`;
//     }
//     if personImport.DATE_OF_BIRTH != "" {
//         optionalFields = optionalFields + xml `<DateOfBirth>${convertDatetoString(personImport.DATE_OF_BIRTH)}</DateOfBirth>`;
//     }
//     if personImport.NI_NUMBER != "" {
//         optionalFields = optionalFields + xml `<NationalInsuranceNumber>${personImport.NI_NUMBER}</NationalInsuranceNumber>`;
//     }

//     xml assignXml = xml `
//         <AssignEmploymentRole diffgr:hasChanges="inserted" diffgr:id="AssignEmploymentRole${index.toString()}" msdata:rowOrder="${index.toString()}">
//             <PersonnelReference>${personImport.PERSON_NUMBER}</PersonnelReference>
//             <EmploymentReference>${personImport.ASG_NUMBER}</EmploymentReference>
//             <EmploymentStatus>${personImport.EOPAS_EMP_STATUS}</EmploymentStatus>
//             <EmploymentRole>${personImport.JOB_FUNCTION_DESC}</EmploymentRole>
//             <Occupation>${personImport.JOB_TITLE}</Occupation>
//             <WorkTelephoneNumber>${personImport.WORK_PHONE_NO}</WorkTelephoneNumber>
//             <WorkEmailAddress>${personImport.WORK_EMAIL_ADDRESS}</WorkEmailAddress>
//             <Organisation>${personImport.L1_DEPT_NAME}</Organisation>
//             <Site>${personImport.L3_DEPT_NAME}</Site>
//             <Department>${personImport.DEPT_NAME}</Department>
//             <AreaOfWork>${personImport.L4_DEPT_NAME}</AreaOfWork>
//             ${optionalFields}
//             <DefaultRole>true</DefaultRole>
//         </AssignEmploymentRole>`;
//     return assignXml;
// }

// # Assignment SOAP wrapper
// # This function takes an employable assignment XML fragment and wraps it within a SOAP envelope.
// # 
// # + assignEmployableFrag - The XML fragment representing employable roles assignment.
// # + return - XML - The fully composed SOAP envelope containing the employable role assignments.
// public function assignEmployableRoleWrapper(xml assignEmployableFrag) returns xml {
//     xml d = xml `
//         <s:Envelope xmlns:s="http://schemas.xmlsoap.org/soap/envelope/">
//             <s:Body xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance">
//                 <importAssignEmploymentRole xmlns="http://www.warwickicsystems.com/Genohsis/">
//                     <DataImportName>Employment Import</DataImportName>
//                     <EmploymentData>
//                         <diffgr:diffgram xmlns:diffgr="urn:schemas-microsoft-com:xml-diffgram-v1" xmlns:msdata="urn:schemas-microsoft-com:xml-msdata">
//                             <DocumentElement xmlns="">
//                                 ${assignEmployableFrag}
//                             </DocumentElement>
//                         </diffgr:diffgram>
//                     </EmploymentData>
//                 </importAssignEmploymentRole>
//             </s:Body>
//         </s:Envelope>`;
//     return d;
// }

// # This function creates an XML batch from a table of HRperson records. 
// #
// # + people - A table of HRperson records.parameter description
// # + return - XML representing personnel data.
// public function buildPersonelXML(table<HRperson> people) returns xml {
//     xml personel = xml ``;
//     int i = 0;
//     foreach HRperson item in people {
//         i += 1;
//         personel = personel + personelFragement(item, i);
//     }
//     return personelWrapper(personel);
// }

// # Description.
// #
// # + people - parameter description
// # + return - return value description
// public function buildAssignEmployableXML(table<HRperson> people) returns xml {
//     xml assignments = xml ``;
//     int i = 0;
//     foreach HRperson item in people {
//         i += 1;
//         assignments = assignments + assignEmployableRoleFragement(item, i);
//     }
//     return assignEmployableRoleWrapper(assignments);
// }

# Function to read an xml file and return the content as a string variable
#
# + filename - parameter description
# + return - return value description
public function xmlFromFile(string filename) returns string|error {
    // Read input from a file
    string|error fileContent = io:fileReadString(filename);
    if fileContent is error {
    }else{
        // Process the file content
        log:printInfo("Input file content: " + fileContent);
    }
    return fileContent;
}
