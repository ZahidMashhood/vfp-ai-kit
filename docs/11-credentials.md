# 11. Passwords and other secrets

An AI that runs your tools needs to log in to things: a SQL Server, a mail
server, an FTP site, a web API. None of those secrets may end up in git, in a
script, on a command line, or in the chat. Here is how.

## The order of preference

1. **No password at all.** For SQL Server, use **Windows authentication**
   (`sqlcmd -E`, `Trusted_Connection=Yes` in a VFP connection string). The
   Windows login is the credential; there is nothing to store or leak.
2. **An encrypted credential file** for tools — PowerShell's
   `Get-Credential` + `Export-Clixml` (below).
3. **A git-ignored settings file** for what the application itself reads —
   with a copy kept in a password manager.

Never: a password in `CLAUDE.md`, in a committed script, as a command-line
argument (`sqlcmd -P …` shows in the process list and in logs), or pasted in
the chat.

## The encrypted credential file (for tools and the AI)

Once, in **your own** PowerShell window (you type the password; the AI never
sees it):

```powershell
Get-Credential -UserName report_reader -Message "SQL login for MyApp" |
    Export-Clixml "$env:USERPROFILE\myapp-sql.cred.xml"
```

Then any script — and the AI — uses it without ever seeing the password:

```powershell
$c = Import-Clixml "$env:USERPROFILE\myapp-sql.cred.xml"
$env:SQLCMDPASSWORD = $c.GetNetworkCredential().Password   # for this process and its children only
sqlcmd -S dbserver -U $c.UserName -C -b -d MyApp -Q "select count(*) from customer"
Remove-Item Env:SQLCMDPASSWORD
```

What the file holds (measured when this kit was written):

- the **password is encrypted** with Windows DPAPI — searching the file for
  the password finds nothing; the field starts `01000000d08c9ddf…`;
- the **user name is plain text**;
- `Import-Clixml` gives the same password back — **only for the same Windows
  user on the same machine.** Copied to another PC or user, it cannot be
  read. That is the protection, and also the catch:
- **after a Windows reinstall the file cannot be read any more.** Keep the
  password itself in a password manager and create the file again.

`SQLCMDPASSWORD` is the variable `sqlcmd` reads instead of `-P`. Set it just
before the call and remove it after, so the password is never on a command
line or in a log.

## Secrets the application reads

A VFP application usually keeps its connection in a settings file or table
(server, database, user, password). For that file:

- **git-ignore it** (templates/gitignore has a line for it) and keep a copy
  outside git — a password manager, an encrypted USB key;
- commit a **sample** with the same structure and no real values
  (`settings.sample.dbf`), so a new machine knows what to fill in;
- prefer Windows authentication there too, where your users' logins allow it.

A plain-text password in that file can be read by anyone who can read the
folder. Encrypting it inside the application (for example with Windows DPAPI
through `CryptProtectData`, or a library such as Christof Wollenhaupt's
foxCryptoNG, docs/14) is a good next step — but that is a change to your
application, to make and test on its own.

**Passwords written in the source itself** (a connection string in a `.prg`,
a password in a form's `Init`) go into git with the first commit, and stay in
its history even after you delete them. Search before that first commit — by
hand (`password`, `pwd=`, `uid=`), or with the password scan in
jefflroberts/vfp-documentation-toolkit (`tools/security/`, Python; docs/14;
not tried here) — and change any password that was ever in a commit.

## Rules for the AI (put them in your `CLAUDE.md`)

- Use the credential file; never ask for, print, or write a password.
- Never put a secret in a file it creates, a commit, or a command line.
- **A production server: connect only with my permission, each time** — name
  the server, the database, and what the query reads. `SELECT` only.
- Output that holds client data (names, amounts) stays outside the repo.
