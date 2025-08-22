import ballerina/os;
import ballerina/io;
import ballerina/http;

function sendJsonToOpasG2(json opasG2Json) returns error? {
    // Call the direct OPASG2 endpoint 
    string url = os:getEnv("opasG2Url");
    string username = os:getEnv("opasG2Username");
    string password = os:getEnv("opasG2Password");

    string credentials = base64Encode(username + ":" + password);
    string authorizationHeader = string `Basic ${credentials}`;

    io:println("Initializing the client...");
    var clientEndpoint = createClient(url);
    if (clientEndpoint is error) {
        io:println("Failed to initialize client: ", clientEndpoint);
        return;
    }
    json bodyContent = opasG2Json;
    io:println("Packing the content...");
    io:println(bodyContent);

    http:Request request = new;
    request.setHeader("Content-Type", "application/json");
    request.setHeader("Authorization", authorizationHeader);
    request.setPayload(bodyContent);
    
   http:Response|error response = clientEndpoint->post("", request);

   if (response is http:Response) {
       var payload = response.getJsonPayload();
       if (payload is json) {
           io:println("Response received: ", payload);
       } else {
           io:println("Failed to get JSON payload: ", payload.message());
       }
   } else {
       io:println("Failed to send the request: ", response.message());
   }    
}

function createClient(string url) returns http:Client|error {
    return new(url);
}

function base64Encode(string input) returns string {
    byte[] inputBytes = input.toBytes();
    return inputBytes.toBase64();
}

function bytesToHexString(byte[] bytes) returns string {
    string result = "";
    foreach int byteValue in bytes {
        result += intToHex(byteValue >> 4) + intToHex(byteValue & 0xF);
    }
    return result;
}

function intToHex(int value) returns string {
    string hexChars = "0123456789abcdef";
    return hexChars.substring(value, value + 1);
}
