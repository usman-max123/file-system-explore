# File System Explorer v1.0

A powerful, interactive shell script tool for Linux that indexes your filesystem and allows you to explore it rapidly. It provides deep metadata inspection, recursive tree views, and user-level file ownership filtering.

**Author:** Muhammad Usman Ghani  
**Version:** 1.0  
**License:** MIT

## 🚀 Features

- **Fast Name Search:** Quickly find files or folders anywhere on your system using partial or full names.
- **Deep Inspection (Option 2):** Get full metadata (Author, Group, Permissions, Size, Inode, etc.) for any file. Includes an ASCII tree view showing the file's surrounding structure.
- **Filesystem Indexing (Option 3):** Builds a local snapshot (cache) of your filesystem for lightning-fast searches without scanning the disk every time.
- **User-level Listing (Option 4):** View all files owned by a specific user, with a choice of a flat list or a structured tree view.
- **Save Reports:** Automatically prompts you to save your search results and reports to the `logs/reports/` directory.

## 📦 Project Structure

```text
file-system-explorer/
├── explore.sh          # Main entry point (menu and user input)
├── install.sh          # Setup script to build the initial index
├── README.md           # Project documentation
├── config/
│   └── settings.conf   # Scan roots, exclusions, limits
├── lib/
│   ├── colors.sh       # Terminal color codes
│   ├── utils.sh        # Helper functions (logging, metadata)
│   ├── scan.sh         # Filesystem scanning and indexing logic
│   ├── search.sh       # Search and path resolution logic
│   ├── tree.sh         # Recursive ASCII tree renderer
│   └── user.sh         # User ownership listing logic
└── logs/               # Auto-generated cache and reports
