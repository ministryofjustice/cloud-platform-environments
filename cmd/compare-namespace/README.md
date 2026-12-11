# Compare namespace

A GitHub Action that checks the Terraform in a pull request on the [cloud-platform-environments](https://github.com/ministryofjustice/cloud-platform-environments/) repository only deploys into the namespace that owns it.

For every `.tf` file changed in the pull request, the action compares the namespace in the file path (`namespaces/<cluster>/<namespace>/...`) with the `namespace` set on each `resource` (in its `metadata` block) and each `module`. Values using `var.<name>` are resolved from the namespace's variables file. Any mismatch is printed and returned as the action output `result`.

It is used by the [compare-namespaces.yaml](../../.github/workflows/compare-namespaces.yaml) workflow.

## How to run locally

You must run the command from the root of the repository, with the pull request's branch checked out, because the changed files are read using their repository-relative paths. Files deleted in the pull request are skipped.

Set the following environment variables:

- `GITHUB_REPOSITORY` - the repository in the format `<owner>/<repo>`, e.g. `ministryofjustice/cloud-platform-environments`.
- `GITHUB_REF` - the pull-request reference, in the format `refs/pull/<pull-request-number>/merge`. A branch ref such as `refs/heads/main` will not work.
- `GITHUB_OAUTH_TOKEN` (optional) - a GitHub token with read access to the repository's `Contents` and `Pull requests`. Without it the GitHub API is called unauthenticated and may be rate limited. It can also be passed with the `-token` flag.

Then run:

```bash
export GITHUB_REPOSITORY=ministryofjustice/cloud-platform-environments
export GITHUB_REF=refs/pull/<pull-request-number>/merge
export GITHUB_OAUTH_TOKEN=$(gh auth token)

go run ./cmd/compare-namespace/compare-namespace.go
```

Output is only printed once all files have been checked. If `GITHUB_REPOSITORY` or `GITHUB_REF` are missing or malformed, the program will panic on start-up.
