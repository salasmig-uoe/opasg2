import universityofedinburgh/java.jms;
import ballerina/log;

public function newJmsConnection() returns jms:Connection|error {
    return new (
        initialContextFactory = "org.apache.activemq.jndi.ActiveMQInitialContextFactory",
        providerUrl = activeMqProviderUrl,
        username = activeMqUserName,
        password = activeMqPassword,
        properties = {"trustAllPackages": "true"} // required for synapse messages
    );
}

public function newTransactedSession(jms:Connection conn) returns jms:Session|error {
    return conn->createSession(jms:SESSION_TRANSACTED);
}

public function newConsumer(jms:Session session, string queueName) returns jms:MessageConsumer|error {
    return session.createConsumer(destination = {
        'type: jms:QUEUE,
        name: queueName
    });
}

public function newProducer(jms:Session session, string queueName) returns jms:MessageProducer|error {
    return session.createProducer(destination = {
       'type: jms:QUEUE,
        name: queueName
    });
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
