# Engineering

Other engineering skills live upstream — see [mattpocock/skills](https://github.com/mattpocock/skills).

## Flutter (this repo)

Rulebook: **[flutter-architecture](./flutter-architecture/SKILL.md)** — numbered architecture rules every Flutter skill follows

### Greenfield / no shell

- **[flutter-bootstrap](./flutter-bootstrap/SKILL.md)** — App shell; run once before feature work

### Feature chain

- **[flutter-repository](./flutter-repository/SKILL.md)** — Data seam: DTO, interface, mock, remote, error enum
- **[flutter-usecase](./flutter-usecase/SKILL.md)** — One operation; DTO → entity; Either branches
- **[flutter-bloc](./flutter-bloc/SKILL.md)** — Completer contract + plain state
- **[flutter-module](./flutter-module/SKILL.md)** — View + Controller on a BLoC; never navigates
- **[flutter-page](./flutter-page/SKILL.md)** — Routed Page composing and coordinating modules
- **[flutter-code-review](./flutter-code-review/SKILL.md)** — Review a diff against the rulebook's rule IDs

Router: **[ask-matt](./ask-matt/SKILL.md)** (includes Flutter section).
