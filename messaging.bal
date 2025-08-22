import ballerina/log;
import universityofedinburgh/java.jms;

# This function sends XML data to the Eopas endpoint.
# If the data couldn't be sent, it logs the XML payload to an error queue.
#
# + producer - A JMS MessageProducer to send error messages to an error queue.
# + eopasXml - The XML data to be sent to Eopas.
# + return - Error message if unable to send the XML data.
public function sendXmlToEopas(jms:MessageProducer producer, xml eopasXml) returns error? {
    // Call the direct EOPAS endpoint (or switch to sendXML() if you prefer OAuth client)
    boolean sendXMLResult = check sendXMLDirect(eopasXml);

    // If failed, log payload to error queue
    if !sendXMLResult {
        jms:TextMessage errorMessage = { content: eopasXml.toString() };
        jms:Error? send = producer->send(errorMessage);
        if send is jms:Error {
            log:printError("Unable to log Error Payload", send);
        }
    }
}

# This function receives messages using the provided JMS MessageConsumer. 
# It constructs a table of HRPerson records based on those messages.
# The function execution stops when the threshold 'eopasThreshold' is reached, or no messages are received for 5 seconds.
#
# + consumer - The jms:MessageConsumer which receives the messages.
# + return - Returns a table of HRperson records or an error.
public function getMessages(jms:MessageConsumer consumer) returns table<HRperson>|error {
    table<HRperson> key(PERSON_NUMBER, ASG_NUMBER) HRPeople = table[];

    int i = 0;
    while (true && i != eopasThreshold) {
        var messageReceived = consumer->receive(5000); // 5 seconds
        if messageReceived is jms:SynapseMessage {
            log:printDebug("=============================");
            log:printDebug("");
            log:printDebug(messageReceived.content);
            log:printDebug("");
            log:printDebug("=============================");
            log:printDebug("");
            HRperson[] assignments = check processXMLmessage(messageReceived.content);
            assignments.forEach(function(HRperson t) {
                HRperson? possible = HRPeople[t.PERSON_NUMBER, t.ASG_NUMBER];
                if possible is HRperson {
                    _ = HRPeople.remove([t.PERSON_NUMBER, t.ASG_NUMBER]);
                } else {
                    i += 1;
                }
                HRPeople.add(t);
            });
        } else if messageReceived is () {
            log:printDebug("No message received within 5 seconds");
            break;
        } else {
            log:printError("Received non-text message or error occurred");
        }
    }
    return HRPeople;
}
