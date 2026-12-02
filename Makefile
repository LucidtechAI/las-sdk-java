.PHONY: *

VERSION := $(shell sed -n 's/^version=//p' gradle.properties)

build:
	./gradlew build

test:
	./gradlew --info test

bundle:
	./gradlew clean publish
	cd build/staging-deploy && zip -qr ../central-bundle.zip ai/lucidtech/las-sdk-java/$(VERSION)

publish: bundle
	./upload-to-central.sh build/central-bundle.zip las-sdk-java-$(VERSION)

java-docs:
	./gradlew clean javadocJar

docs: # See here for doxybook2 installation instructions https://github.com/matusnovak/doxybook2#Install
	doxygen

# The mock API serves the API spec from when the SDK was last updated, as it is what the SDK implements
prism-start:
	@echo "Starting mock API..."
	docker run -t \
		--init \
		--detach \
		-p 4010:4010 \
		stoplight/prism:3.2.8 mock -d -h 0.0.0.0 \
		https://raw.githubusercontent.com/LucidtechAI/cradl-docs/9395d567ca1222608abec97d48a98211ab0d4857/reference/restapi/oas.json \
		> /tmp/prism.cid
