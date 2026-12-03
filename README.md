# Java SDK for Lucidtech AI Services API

## Documentation

[Link to docs](https://docs.lucidtech.ai/java/v1/index.html)

## Usage

### Preconditions

- Documents must be in upright position
- Only one receipt or invoice per document is supported
- Supported file formats are: jpeg, pdf

### Quick start

```java
import java.nio.file.Files;
import java.nio.file.Paths;

import org.json.JSONArray;
import org.json.JSONObject;

import ai.lucidtech.las.sdk.Client;
import ai.lucidtech.las.sdk.ContentType;
import ai.lucidtech.las.sdk.Credentials;

public class Main {
    public static void main(String[] args) throws IOException, URISyntaxException {
        // TODO enter values from your API Key:
        Credentials credentials = new Credentials(
            clientId,
            clientSecret,
            authEndpoint,
            apiEndpoint
        );
        // TODO change values:
        String modelName = "las:organization:cradl/las:model:invoice";
        String pdf = "<filename>.pdf";
        
        Client client = new Client(credentials);
        JSONObject document = client.createDocument(Files.readAllBytes(Paths.get(pdf)), ContentType.PDF);
        String documentId = document.getString("documentId");
        JSONObject prediction = this.createPrediction(documentId, modelName);
        JSONArray fields = (JSONArray) prediction.get("predictions");
        fields.forEach(item -> {
            JSONObject f = (JSONObject) item;
            System.out.println(f.getString("label") + " = " + f.getString("value") + " (" + f.getFloat("confidence") + ")");
        });
    }
}
```

## Contributing

### Prerequisites

* Gradle
* Lucidtech AI Services credentials

#### Arch

```bash
$ pacman -S gradle
```

### Run tests
To run tests, the following environment variables should be present and contain valid AWS credentials:
- TEST_LAS_CLIENT_ID
- TEST_LAS_CLIENT_SECRET
- TEST_LAS_AUTH_ENDPOINT
- TEST_LAS_API_ENDPOINT
```bash
$ gradle test
```
### Use linter

```bash
$ pmd -d . -R ruleset.xml 
```

## Publishing

Releases are published to Maven Central by the [Publish workflow](.github/workflows/publish.yml) when a GitHub
release is published. The release's tag must be the version in gradle.properties prefixed with `v`, such as `v4.0.1`.

The workflow runs in the `maven-central` environment, which holds these secrets:

* `CENTRAL_USERNAME` and `CENTRAL_PASSWORD`: a user token from [the Central Portal](https://central.sonatype.com/account)
  for an account with access to the `ai.lucidtech` namespace
* `SIGNING_KEY` and `SIGNING_PASSWORD`: the ASCII-armored private PGP key that signs the release, and its passphrase.
  Its public key must be on a public keyserver, such as keyserver.ubuntu.com

If the workflow fails, first look for the deployment in [the Portal](https://central.sonatype.com/publishing/deployments),
as one it accepted may still be published. If the version wasn't published, delete the GitHub release and its tag,
merge the fix, and publish the release again. Until the tag is deleted, the version check treats the version as
released, and re-running the workflow builds the tagged commit without the fix.

To publish from your own machine instead, set the same four values as environment variables, with
`ORG_GRADLE_PROJECT_signingKey` and `ORG_GRADLE_PROJECT_signingPassword` for the key, and run:

```sh
$ make publish
```

Then push the tag `v<version>` on the commit you published, so that the version check treats the version as released.

`make bundle` builds and signs the bundle in build/central-bundle.zip without uploading it.
