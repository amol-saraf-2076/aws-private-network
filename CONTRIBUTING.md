# Contributing

Thanks for considering a contribution.

## Before opening a pull request

1. Open an issue first for substantial changes so the proposed behavior can be discussed.
2. Keep changes focused and explain the AWS/Terraform behavior they address.
3. Run the checks from the repository root:

   ```sh
   python -m unittest -v
   terraform init -backend=false
   terraform fmt -check -recursive
   terraform validate
   terraform test
   ```

4. Update the README when inputs, outputs, resource behavior, or security boundaries change.
5. Include or update regression tests for behavior changes.

## Pull request expectations

- Describe the motivation, implementation, and relevant trade-offs.
- Include test results and note any checks you could not run.
- Do not include credentials, Terraform state, account IDs, private keys, or production data.
- Avoid unrelated formatting or generated-file changes.
