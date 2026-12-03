# Java SDK for Lucidtech AI Services API

## Documentation

[Link to docs](https://docs.lucidtech.ai/java/v1/index.html)

## Installation

Releases from 4.0.1 on are served by [JitPack](https://jitpack.io/#LucidtechAI/las-sdk-java). Earlier versions are on
Maven Central as `ai.lucidtech:las-sdk-java`.

With Gradle:

```gradle
repositories {
    mavenCentral()
    maven {
        url 'https://jitpack.io'
        content { includeGroup 'com.github.LucidtechAI' }
    }
}

dependencies {
    implementation 'com.github.LucidtechAI:las-sdk-java:v4.0.1'
}
```

With Maven:

```xml
<repositories>
    <repository>
        <id>jitpack.io</id>
        <url>https://jitpack.io</url>
    </repository>
</repositories>

<dependencies>
    <dependency>
        <groupId>com.github.LucidtechAI</groupId>
        <artifactId>las-sdk-java</artifactId>
        <version>v4.0.1</version>
    </dependency>
</dependencies>
```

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

### Prerequisites

* Gradle [help](https://docs.gradle.org/current/userguide/userguide.html)
* PGP key [help](https://central.sonatype.org/pages/working-with-pgp-signatures.html)
* gradle.properties [help](https://central.sonatype.org/pages/gradle.html)
* GRADLE_USER_HOME defined to point at directory containing above file
* Adjust version in gradle.properties in project root
* Use suffix "-SNAPSHOT" in version to test publish before publishing to production repo. (0.0.1-SNAPSHOT etc)

### Usage

```sh
$ make publish
```

## Publishing

1. Merge a pull request that updates `version` in gradle.properties and the changelog.
2. Publish a GitHub release whose tag is the version prefixed with `v`, such as `v4.0.1`.

The [Publish workflow](.github/workflows/publish.yml) then checks that the tag is the version and has JitPack build
the release from the tag, as set up in [jitpack.yml](jitpack.yml). If the build fails, the workflow prints JitPack's
build log, and the fix is released as a new version. JitPack keeps what it built for a tag, and freezes it after 7 days.

`make install` installs the library in your local Maven repository, as JitPack does.
