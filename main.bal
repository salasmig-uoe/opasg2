import universityofedinburgh/java.jms;
import ballerinax/activemq.driver as _;
import ballerinax/activemq.driver as _;
import ballerina/log;
import ballerina/os;
import ballerina/io;


// How many messages to get at any one time
configurable int eopasThreshold = ?;
 
// How long to wait for a message
int messageTimeout = 500;

configurable string activeMqProviderUrl = ?;
configurable string activeMqUserName = ?;
configurable string activeMqPassword = ?;
configurable string activeMqQueue = ?;
configurable boolean retryCheck = ?;

string eopasErrorQueue = "hr_atom_healthandsafety_eopas" + "_mq_error";
string eopasRetryQueue = "hr_atom_healthandsafety_eopas" + "_mq_retry";

//Add a retry queue

string eopasapi_Integration_URL = os:getEnv("CHOREO_EPOASINTERNALCONNECTION_SERVICEURL");
string eopasapi_Integration_clientID = os:getEnv("CHOREO_EPOASINTERNALCONNECTION_CONSUMERKEY");
string eopasapi_Integration_clientSecret = os:getEnv("CHOREO_EPOASINTERNALCONNECTION_CONSUMERSECRET");
string eopasapi_Integration_tokenUrl = os:getEnv("CHOREO_EPOASINTERNALCONNECTION_TOKENURL");
string eopasapi_Integration_theAPIKey = os:getEnv("CHOREO_EPOASINTERNALCONNECTION_CHOREOAPIKEY");

configurable string eopasWebservUrl = ?;
configurable string eopasAuthString = ?;

boolean tranasactionFlg = false;



public function main() returns error? {

    error? testJsonResult = testJson();
    if testJsonResult is error {

    }


    // Log file to help ops
    error? logFileResult = log:setOutputFile("./logs/myfile.log", log:APPEND);
    if logFileResult is error {
        log:printError("Failed to set log file", 'error = logFileResult);
    }

    log:printDebug("Logging into queue: " + activeMqQueue);

    if retryCheck {
        error? retryRes = checkRetryQueues();
        if retryRes is error {
            log:printError("Retry processing encountered an error", retryRes);
        }
    }

    // JMS connection/resources
    jms:Connection connection = check newJmsConnection();
    jms:Session session = check newTransactedSession(connection);

    jms:MessageConsumer consumer = check newConsumer(session, activeMqQueue);
    jms:MessageProducer errorProducer = check newProducer(session, eopasErrorQueue);

    log:printDebug("Getting new messages");
    table<HRperson>|error HRPeople = getMessages(consumer);
    if HRPeople is error {
        log:printError(HRPeople.message(), HRPeople);
    } else {
        log:printInfo("Number of people got " + HRPeople.length().toString());
        if HRPeople.length() > 0 {
            xml personnelXml = buildPersonelXML(HRPeople);
            log:printInfo(personnelXml.toString());

            xml assignEmployXml = buildAssignEmployableXML(HRPeople);
            log:printInfo(assignEmployXml.toString());

            // Send batches (Employment and Assignment). Failed payloads are put on error queue.
            error? empRes = sendXmlToEopas(errorProducer, personnelXml);
            if empRes is error {
                log:printError("Failed to Send to EOPAS! - Employment", empRes);
            }
            error? asgRes = sendXmlToEopas(errorProducer, assignEmployXml);
            if asgRes is error {
                log:printError("Failed to Send to EOPAS! - Assignment", asgRes);
            }
        }
    }
    // TODO: Uncomment the follwing code to consume the messages from the queue
    // jms:Error? commitRes = session->'commit();
    // if commitRes is jms:Error {
    //     log:printError("Unable to commit JMS session", commitRes);
    // }

    // Close resources
    check session->close();
    check connection->close();
}

public function testJson() returns error?
{
    string|error loadedXml = xmlFromFile(filename="/mnt/c/Users/msalasz/wso2/bal/eopas-feeds-msg1.xml");
    if loadedXml is string {
        HRperson [] assignments = check processXMLmessage(loadedXml);
        table<HRperson> key(PERSON_NUMBER, ASG_NUMBER) HRPeople = table[];
        assignments.forEach(function(HRperson t) {
            HRperson? possible = HRPeople[t.PERSON_NUMBER, t.ASG_NUMBER];
            if possible is HRperson {
                _ = HRPeople.remove([t.PERSON_NUMBER, t.ASG_NUMBER]);
                }
                _ = HRPeople.add(t);
        });

        log:printInfo("Number of people got " + HRPeople.length().toString());
        if HRPeople.length() > 0 {
            // Sending personnel information to OpasG2
            json personnelJson = check buildPersonelJSON(HRPeople);
            if personnelJson is json {
                log:printInfo(personnelJson.toJsonString());
            }
            // Sending the profile information to OpasG2
            json assignEmployJson = check buildAssignEmployableJSON(HRPeople);
            if assignEmployJson is json {
                log:printInfo(assignEmployJson.toString());
            }
            // Send batches (Employment and Assignment). Failed payloads are put on error queue.
            error? empRes = sendJsonToOpasG2(personnelJson);
            if empRes is error {
                log:printError("Failed to Send Personnel to OpasG2! - Employment", empRes);
            }
            error? asgRes = sendJsonToOpasG2(assignEmployJson);
            if asgRes is error {
                log:printError("Failed to Send Roles to OpasG2! - Assignment", asgRes);
            }
        }
        log:printDebug(assignments.toString());
    }
}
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
