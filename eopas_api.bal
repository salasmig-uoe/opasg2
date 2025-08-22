import ballerina/http;
import ballerina/io;
import ballerina/log;

# Sends the payload to the EOPAS API via OAuth client (if required).
#
# + payload - parameter description
# + return - the error if there is one or a bool indicating the result of the operation
public function sendXML(xml payload) returns error|boolean {
    http:Client eopasClient = check new (eopasapi_Integration_URL,
        auth = {
            tokenUrl: eopasapi_Integration_tokenUrl,
            clientId: eopasapi_Integration_clientID,
            clientSecret: eopasapi_Integration_clientSecret
        }
    );

    http:Request req = new;
    req.setHeader("Choreo-API-Key", eopasapi_Integration_theAPIKey);
    req.addHeader("Content-Type", "text/xml");
    req.setXmlPayload(payload);

    http:Response|error response = eopasClient->post("/endpoint", req);
    if response is http:Response {
        string result = check response.getTextPayload();
        log:printDebug("Received: " + result);
        xml outputXml = check xml:fromString(stripXMLHeader(result));
        boolean out = check processOutput(outputXml);
        return out;
    } else {
        error err = response;
        io:println("Error sending request: ", err.message(), err);
        return false;
    }
}

#  Sends the payload directly to EOPAS
#
# + payload - the data to send
# + return - the error if there is one or a bool indicating the result of the operation
public function sendXMLDirect(xml payload) returns error|boolean{
    // eopas client
    http:Client eopasClient = check new (eopasWebservUrl);
    http:Request req = new;
    req.setHeader("Authorization", eopasAuthString);
    req.addHeader("Content-Type", "text/xml");
    req.setXmlPayload(payload);
    http:Response|error response = eopasClient->post("/import_webservices.asmx?wsdl", req);
    // check if it is an HTTP Response
    if (response is http:Response) {
        string result = check response.getTextPayload();
        log:printDebug("Received: " +  result);
        // TODO: Add in handler for HTTP code
        xml outputXml = check xml:fromString(stripXMLHeader(result));
        boolean out = check processOutput(outputXml);
        if (out == true) {
            return true;
        }else{
            return false;
        }
    } else {
        error err = response;
        io:println("Error sending request: ", err.message(), err);
        return false;
    }
}