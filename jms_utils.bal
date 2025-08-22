import universityofedinburgh/java.jms;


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
