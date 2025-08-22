import ballerina/log;
import universityofedinburgh/java.jms;

public function checkRetryQueues() returns error? {
    jms:Connection connection = check newJmsConnection();
    jms:Session session = check newTransactedSession(connection);

    jms:MessageConsumer consumer = check newConsumer(session, eopasRetryQueue);
    jms:MessageProducer errorProducer = check newProducer(session, eopasErrorQueue);

    while (true) {
        var messageReceived = consumer->receive(5000);
        if messageReceived is jms:TextMessage {
            string textPayload = messageReceived.content;
            log:printInfo("Received retry message: " + textPayload);
            xml xmlPayload = check xml:fromString(textPayload);
            error? sendXmlToEopasResult = sendXmlToEopas(errorProducer, xmlPayload);
            if sendXmlToEopasResult is error {
                // rollback the transaction
                check session->'rollback();
            }
        } else if messageReceived is () {
            log:printInfo("No retry message received within 5 seconds");
            break;
        } else {
            log:printError("Received non-text message or error occurred in retry processing");
        }
    }

    check session->'commit();
    check session->close();
    check connection->close();
}
