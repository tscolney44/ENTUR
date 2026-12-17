# Security policy

## Reporting a vulnerability

Please do not publish exploitable vulnerabilities or exposed credentials in public issues. Contact the repository owner privately through GitHub's security reporting feature where available.

## Credential handling

- Never commit VoidDrive API keys, Supabase service-role keys, database passwords, OAuth client secrets, signing keystores, or private signing keys.
- Keep local credentials in ignored `.env.local` files.
- Store deployment credentials in Supabase secrets or GitHub Actions secrets as appropriate.
- Only public Supabase publishable keys may be included in client configuration.
- Rotate any credential that is accidentally committed or shared publicly.

## Scope

ENTUR handles user accounts, viewing history, and access to paid/controlled video infrastructure. Authorization must be enforced by trusted backend code and database policies, not only by client UI.
