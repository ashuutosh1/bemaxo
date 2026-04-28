const amplifyconfig = '''{
  "UserAgent": "aws-amplify-cli/2.0",
  "Version": "1.0",
  "auth": {
    "plugins": {
      "awsCognitoAuthPlugin": {
        "UserAgent": "aws-amplify-cli/0.1.0",
        "Version": "0.1.0",
        "IdentityManager": {
          "Default": {}
        },
        "CognitoUserPool": {
          "Default": {
            "PoolId": "ap-south-1_oRYeDHK3e",
            "AppClientId": "YOUR_CLIENT_ID",
            "Region": "ap-south-1"
          }
        }
      }
    }
  },
  "api": {
    "plugins": {
      "awsAPIPlugin": {
        "bemaxo-dev": {
          "endpointType": "GraphQL",
          "endpoint": "https://oc2c34rawnamvf774wg44iqgua.appsync-api.ap-south-1.amazonaws.com/graphql",
          "region": "ap-south-1",
          "authorizationType": "AMAZON_COGNITO_USER_POOLS",
          "apiKey": "da2-xtwpzwb2une2zmdusgipxhrlcq"
        }
      }
    }
  },
  "storage": {
    "plugins": {
      "awsS3StoragePlugin": {
        "bucket": "YOUR_BUCKET_NAME",
        "region": "ap-south-1",
        "defaultAccessLevel": "guest"
      }
    }
  }
}''';
