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
```

## 🛠️ Installation

### Prerequisites
- A Linux operating system (Ubuntu, Debian, Fedora, Arch, etc.)
- `bash` shell
- `numfmt` (part of `coreutils`, usually pre-installed on all major Linux distributions)

### Method 1: Automatic Setup (Recommended)
This method builds the initial filesystem index automatically.

1. Clone the repository:
   ```bash
   git clone https://github.com/usman-max123/file-system-explore.git
   cd file-system-explore
   ```

2. Make the scripts executable:
   ```bash
   chmod +x explore.sh install.sh
   ```

3. Run the installer:
   ```bash
   ./install.sh
   ```
   *Note: If you run `./install.sh` as a normal user, it will only index your `$HOME` directory (which is fast and recommended). If you run it with `sudo ./install.sh`, it will index the entire root filesystem.*

### Method 2: Manual Setup
If you prefer to set things up manually without running the installer script:

1. Clone the repository:
   ```bash
   git clone https://github.com/usman-max123/file-system-explore.git
   cd file-system-explore
   ```

2. Make the main script executable:
   ```bash
   chmod +x explore.sh
   ```

3. Create the log directories:
   ```bash
   mkdir -p logs/reports
   ```

4. Run the script:
   ```bash
   ./explore.sh
   ```
   *(The script will automatically detect that no index exists and will build one for you on the first run).*

### Method 3: Run Globally (Optional)
If you want to run the tool from anywhere on your system without typing the full path:

1. Create a symbolic link to your `/usr/local/bin`:
   ```bash
   sudo ln -s "$(pwd)/explore.sh" /usr/local/bin/fs-explorer
   ```
2. Now you can run the tool from any directory by simply typing:
   ```bash
   fs-explorer
   ```

## 💻 Usage

Run the main script:
```bash
./explore.sh
```

### Menu Options:
1. **Search by name:** Find files/folders using partial names.
2. **Inspect a folder/file:** Enter a name or path to see its metadata and tree.
3. **Rebuild filesystem index:** Re-scan the disk to update the cache.
4. **List everything owned by a user:** View all files owned by `ubuntu` (or any user) in Tree or List format.
5. **Exit.**

## ⚙️ Configuration

You can customize the behavior of the explorer by editing `config/settings.conf`:
- `SCAN_ROOTS`: The directory to scan (default is `$HOME` for speed, change to `/` for the whole system).
- `EXCLUDE_PATHS`: Directories to skip (e.g., `/proc`, `/sys`).
- `MAX_RESULTS`: Limit the number of search results (default is 200).
- `MAX_DEPTH`: Default depth for tree views.

## 🤝 Contributing

Contributions, issues, and feature requests are welcome! Feel free to check the [issues page](https://github.com/usman-max123/file-system-explore/issues) if you want to contribute.
