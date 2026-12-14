package utils

import (
	"errors"
	"fmt"
	"strings"
	"testing"
)

type MockedAPIReturn struct {
	MockResponse APIResponse
	MockError    error
}

type Args struct {
	diff         string
	mockResponse MockedAPIReturn
}

func mockGetLatestModuleVersion(mockedReturn MockedAPIReturn) func(string) (APIResponse, error) {
	return func(moduleName string) (APIResponse, error) {
		return mockedReturn.MockResponse, mockedReturn.MockError
	}
}

func generateMockedReturns(diff string, mockedResponse MockedAPIReturn) Args {
	return Args{diff, mockedResponse}
}

func generateTerraformDiff(addedLines ...string) string {
	var diff strings.Builder
	fmt.Fprintf(&diff, "diff --git a/main.tf b/main.tf\nnew file mode 100644\nindex 0000000..1111111\n--- /dev/null\n+++ b/main.tf\n@@ -0,0 +1,%d @@\n", len(addedLines))

	for _, line := range addedLines {
		fmt.Fprintf(&diff, "+ %s\n", line)
	}

	return diff.String()
}

func TestCheckModuleVersions(t *testing.T) {
	validSHA := "0123456789abcdef0123456789abcdef01234567"
	differentSHA := "abcdef0123456789abcdef0123456789abcdef01"

	validAPIResponse := APIResponse{RepoName: "cloud-platform-terraform-foo", LatestVersion: "0.0.0", LatestSHA: validSHA}
	validAPIResponseNoVersion := APIResponse{RepoName: "cloud-platform-terraform-foo", LatestVersion: "", LatestSHA: ""}
	validMockedResponse := MockedAPIReturn{MockResponse: validAPIResponse, MockError: nil}
	validMockedResponseNoVersion := MockedAPIReturn{MockResponse: validAPIResponseNoVersion, MockError: nil}
	invalidMockedResponseWithVersion := MockedAPIReturn{MockResponse: validAPIResponse, MockError: nil}
	invalidResponse := MockedAPIReturn{MockResponse: validAPIResponse, MockError: errors.New("API is down!")}

	tests := []struct {
		name    string
		args    Args
		wantErr bool
	}{
		{"GIVEN no matches in the diff THEN don't fail", generateMockedReturns("no matches here", validMockedResponse), false},
		{"GIVEN an updated module with the correct version THEN don't fail", generateMockedReturns(generateTerraformDiff(`source = "github.com/ministryofjustice/cloud-platform-terraform-foo?ref=0.0.0"`), validMockedResponse), false},
		{"GIVEN multiple updated modules with versions AND the api returns versions THEN pass", generateMockedReturns(generateTerraformDiff(`source = "github.com/ministryofjustice/cloud-platform-terraform-foo?ref=0.0.0"`, `source = "github.com/ministryofjustice/cloud-platform-terraform-foo?ref=0.0.0"`), validMockedResponse), false},
		{"GIVEN an updated module with no version AND the api returns no version THEN pass", generateMockedReturns(generateTerraformDiff(`source = "github.com/ministryofjustice/cloud-platform-terraform-foo"`), validMockedResponseNoVersion), false},
		{"GIVEN an updated module with no version AND the api returns a version THEN fail", generateMockedReturns(generateTerraformDiff(`source = "github.com/ministryofjustice/cloud-platform-terraform-foo"`), invalidMockedResponseWithVersion), true},
		{"GIVEN an updated module with a version AND the api returns a version BUT it is a different version THEN fail", generateMockedReturns(generateTerraformDiff(`source = "github.com/ministryofjustice/cloud-platform-terraform-foo?ref=1.1.1"`), validMockedResponse), true},
		{"GIVEN an updated module pinned to the latest SHA THEN don't fail", generateMockedReturns(generateTerraformDiff(`source = "github.com/ministryofjustice/cloud-platform-terraform-foo?ref=`+validSHA+`"`), validMockedResponse), false},
		{"GIVEN an updated module pinned to an old SHA THEN fail", generateMockedReturns(generateTerraformDiff(`source = "github.com/ministryofjustice/cloud-platform-terraform-foo?ref=`+differentSHA+`"`), validMockedResponse), true},
		{"GIVEN an updated module with an invalid ref THEN fail", generateMockedReturns(generateTerraformDiff(`source = "github.com/ministryofjustice/cloud-platform-terraform-foo?ref=foobar"`), validMockedResponse), true},
		{"GIVEN an API error THEN fail", generateMockedReturns(generateTerraformDiff(`source = "github.com/ministryofjustice/cloud-platform-terraform-foo?ref=1.1.1"`), invalidResponse), true},
	}

	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			getVersionFn := mockGetLatestModuleVersion(tt.args.mockResponse)

			if err := CheckModuleVersions(tt.args.diff, getVersionFn); (err != nil) != tt.wantErr {
				t.Errorf("CheckModuleVersions() error = %v, wantErr %v", err, tt.wantErr)
			}
		})
	}
}
