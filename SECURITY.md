# Security policy

## Reporting a vulnerability

Please **do not open a public issue** for security problems.

Report them privately through GitHub: **Security → Report a vulnerability** on this repository (private vulnerability reporting is enabled). Include the steps to reproduce, the affected file or command, and the impact you see.

You will get an acknowledgement within 7 days. A fix or mitigation will be published as soon as it is ready, and you will be credited unless you prefer not to be.

## Scope and design

ScriptReel runs entirely on your own machine. It has no server component and collects no telemetry.

- **Network access** happens only during setup and first use:
  - `three` comes from the npm registry, pinned and checked against its integrity hash.
  - `mlx-audio` comes from PyPI, pinned.
  - The voice models come from Hugging Face.
- **Rendering:** a local HTTP server is bound to `127.0.0.1` only. Its path traversal checks keep it inside the project folder. Headless Chrome uses a fresh temporary profile.
- **No secrets** are needed or stored.

## Supported versions

Only the latest commit on `main` is supported.
