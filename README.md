# Valkey documentation

The command pages and topics live next to the code now.
Valkey's are in [`docs/`](https://github.com/valkey-io/valkey/tree/unstable/docs)
in [valkey-io/valkey](https://github.com/valkey-io/valkey), which also explains
how to write them.
Each module's are in `docs/` in the module's repository.
The [Valkey Bundle](topics/valkey-bundle.md) page stays here, in `topics/`,
with its menu entry in `modules-nav/valkey-bundle.yml`.

This repo builds the man pages from those repositories, and holds data for the
website: the clients, modules, libraries and tools listed below.

## Installing man pages

This repo comes with a Makefile to build and install man pages.

```bash
make VALKEY_ROOT=path/to/valkey VALKEY_BLOOM_ROOT=path/to/valkey-bloom              \
     VALKEY_JSON_ROOT=path/to/valkey-json VALKEY_SEARCH_ROOT=path/to/valkey-search  \
     VALKEY_LARGE_OBJECT_ROOT=path/to/valkey-large-object                           \
     VALKEY_LDAP_ROOT=path/to/valkey-ldap
sudo make install INSTALL_MAN_DIR=/usr/local/share/man
```

Prerequisites: GNU Make, Python 3, Python 3 YAML (pyyaml), Pandoc.
The scripts need the valkey code repo, at a version that has its docs in
`docs/`, for the pages and the command metadata in `src/commands/`.
The module repos are optional; without one, its commands and topics are skipped.
The module API reference is generated from valkey's `src/module.c`, which needs
Ruby and valkey's git tags (for the "Available since" versions); without Ruby,
it's skipped.

The pages are generated under `_build/man/` by default. The default install
location is `/usr/local/share/man` (in the appropriate subdirectories).

To uninstall the man pages, run as root `make uninstall INSTALL_MAN_DIR=/usr/local/share/man`.

It's also possible to build local HTML files for local usage, using `make html`.
These HTML files are generated under `_build/html/` by default. The starting
point of the documentation is `topics/index.html`.

## Clients, modules, libraries, tools

We maintain links to clients, modules, libraries and tools in various languages in
JSON files stored under `clients/`, `modules/`, `libraries/` and `tools/`
respectively.

**Note**:  Clients listed here, while fully compatible with Valkey, are not all official clients for Valkey.
They are maintained by their original developers.

All clients are listed under language specific sub-folders of [clients](./clients)

The path follows the pattern: ``clients/{language}/{repository}.json``.
The ``{language}`` component of the path is the path-safe representation
of the full language name which is mapped in [languages.json](./languages.json).

Each client's JSON object represents the details displayed on the [clients documentation page](https://valkey.io/clients/), which are also detailed in [clients/README.md](clients/README.md).

For example [clients/go/valkey-go.json](./clients/go/valkey-go.json):

```json
{
    "name": "valkey-go",
    "description": "A fast Golang Valkey client that supports Client Side Caching and Auto Pipelining.",
    "recommended": true
}
```

Modules, libraries and tools follow a similar structure under their respective directories.
