# google photos takeout helper neo - debloated

simplified windows-only version of gpth neo. removes albums, interactive prompts, and unnecessary features.

## quick start

1. download `gpth.exe` from releases
2. create a `Takeout` folder next to `gpth.exe`
3. extract your google takeout photos into `Takeout/`
4. run: `gpth.exe`
5. photos organized in `Outtake/` folder

## what was removed

- albums (completely ignored now)
- interactive prompts (no questions asked)
- multi-platform support (windows only)
- unnecessary cli options

## what still works

- date extraction from json, exif, filenames, folders
- file deduplication
- extension fixing
- media organization

## usage

```
gpth.exe                           # use defaults (./Takeout → ./Outtake)
gpth.exe --divide-to-dates 2       # year/month folders
gpth.exe --divide-to-dates 3       # year/month/day folders
gpth.exe --verbose                 # see details
gpth.exe --input x --output y      # custom paths
```

see `gpth.exe --help` for all options

## based on

fork of [GooglePhotosTakeoutHelper Neo](https://github.com/Xentraxx/GooglePhotosTakeoutHelper)

| Argument                        | Description                                           | Technical Details                                                                                                                                                   | When to Use                                                                                                   |
|---------------------------------|-------------------------------------------------------|---------------------------------------------------------------------------------------------------------------------------------------------------------------------|---------------------------------------------------------------------------------------------------------------|
| `--fix-extensions=none`         | **Disable extension fixing entirely**                 | Files keep their original extensions regardless of content type. EXIF writing may fail for mismatched files.                                                        | When you're certain all extensions are correct, or when you want to preserve original filenames at all costs. |
| `--fix-extensions=standard`     | **Default: Fix extensions but skip TIFF-based files** | Renames files where extension doesn't match MIME type, but avoids TIFF-based formats (like RAW files from cameras) which are often misidentified by MIME detection. | **Recommended for most users**. Balances safety with effectiveness. Good for typical Google Photos exports.   |
| `--fix-extensions=conservative` | **Skip both TIFF-based and JPEG files**               | Most cautious approach - only fixes clearly incorrect extensions while avoiding both TIFF formats AND actual JPEG files to prevent any potential issues.            | When you have valuable photos and want maximum safety, or when you've had issues with previous modes.         |
| `--fix-extensions=solo`         | **Fix extensions then exit immediately**              | Performs extension fixing as a standalone operation without running the full GPTH processing pipeline. Useful for preprocessing files before the main operation.    | When you want to fix extensions first, then run GPTH again, or when integrating with other tools.             |

#### Why These Modes Exist

**The TIFF Problem**: Many RAW camera formats (CR2, NEF, ARW, etc.) are based on the TIFF specification internally. Standard MIME type detection often identifies these as `image/tiff`, which could cause the tool to rename `photo.CR2` to `photo.CR2.tiff`, potentially breaking camera software compatibility. This is why renaming `image/tiff` is excluded by default.

**ExifTool Dependencies**: When extensions don't match content, ExifTool operations fail. The extension fixing resolves this by ensuring filenames accurately reflect file content, enabling proper metadata writing.


#### Practical Examples

**Scenario 1: Google Photos Storage Saver**
- Original file: `vacation_sunset.heic` (HEIC format from iPhone)
- Google Photos compresses it to JPEG but keeps name: `vacation_sunset.heic`
- File header shows: JPEG, Extension suggests: HEIC
- `standard` mode renames to: `vacation_sunset.jpg`

**Scenario 2: Camera RAW File**
- Camera file: `DSC_0001.NEF` (Nikon RAW)
- MIME detection might identify as: TIFF (since NEF is TIFF-based)
- `standard` mode: **Skips** (protects RAW files)
- `conservative` mode: **Skips** (protects RAW files)
- `none` mode: **No change** (leaves as-is)

**Scenario 3: Web Download**
- Downloaded as: `image.png`
- Actually contains: JPEG data
- `standard` mode renames to: `image.jpg`
- `conservative` mode: **Skips** (avoids touching JPEG content)

### Other Options

| Argument           | Description                                              |
|--------------------|----------------------------------------------------------|
| `--interactive`    | Force interactive mode                                   |
| `--save-log`, `-l` | Save a log file into output folder (enabled by default)  |
| `--verbose`, `-v`  | Show detailed logging output                             |
| `--fix`            | Special mode: fix dates in any folder (not just Takeout) |
| `--help`, `-h`     | Show help and exit                                       |

### Example Commands

**Basic usage:**
```bash
gpth --input "~/Takeout" --output "~/Photos" --albums "shortcut"
```

**Move files with year folders:**
```bash
gpth --input "~/Takeout" --output "~/Photos" --divide-to-dates 1
```

**Full metadata processing:**
```bash
gpth --input "~/Takeout" --output "~/Photos" --transform-pixel-mp jpg --albums "duplicate-copy"
```

**Separate partner shared media with date organization:**
```bash
gpth --input "~/Takeout" --output "~/Photos" --transform-pixel-mp jpg --divide-partner-shared --divide-to-dates 1
```

**Fix dates in existing folder:**
```bash
gpth --fix "~/existing-photos"
```

## Features & Capabilities

### 📅 Date Extraction
GPTH uses multiple methods to determine correct photo dates:
1. **JSON metadata** (most accurate)
2. **EXIF data** from photo files
3. **Filename patterns** (Screenshot_20190919-053857.jpg, etc.)
4. **Aggressive matching** for difficult cases
5. **Folder year extraction** (Photos from 2005 → January 1, 2005)

### 🔍 Duplicate Detection
Removes identical files using content hashing, keeping the best copy (shortest filename, most metadata).

### 🌍 GPS Coordinates & Timestamps
Extracts location data and timestamps from JSON files and writes them to media file EXIF data for compatibility with photo viewers and other applications.

### 🎯 Smart File Handling
- **Motion Photos**: Pixel .MP/.MV files can be converted to .mp4
- **HEIC/RAW support**: Handles modern camera formats
- **Unicode filenames**: Properly handles international characters
- **Large files**: Optional size limits for resource-constrained systems

### 🤝 Partner Sharing Support
Separates partner shared media from personal uploads for better organization:
- **Automatic Detection**: Identifies partner shared photos from JSON metadata
- **Separate Folders**: Moves partner shared media to `PARTNER_SHARED` folder
- **Date Organization**: Applies same date division structure to partner shared content
- **Album Compatibility**: Works with all album handling modes

**Enable partner sharing separation:**
```bash
gpth --input "~/Takeout" --output "~/Photos" --divide-partner-shared
```

### 📁 Flexible Organization
- Multiple date-based folder structures
- Preserve or reorganize album structure
- Move files efficiently from input to organized output structure
- Group Special Folders (`Trash`, `Archive`, `Locked Folder`) into `Special Folder` directory
- Group Untitled Albums into `Untitled Albums` directory

### 🔄 Auto-Resume Capability
- The tool detects if a previous execution was interrupted, and if so, when running again over the same output folder, it tries to resume from the step where it was interrupted.
- For this function to work, the input and ouput folders should be the same as the previous execution.

> [!IMPORTANT]  
> - This feature only works if you maintain your input and output folder from the previous execution and if the files in your input folder are not in Zip format.
> - If you used the flag `--keep-input` in your first execution, then for the resume to take effect you need to use as input folder the folder where your input was cloned (typically with the same name as your input folder and a suffix like `_tmp`).

## Changelog
- Find the whole changelog file [here](CHANGELOG.md)

## Troubleshooting

### Common Issues

**"No photos found"**: Make sure you have a unified Takeout folder structure with "Photos from YYYY" folders.

**Permission errors**: Run with administrator/sudo privileges if moving files across drives.

**Memory issues**: Use `--limit-filesize` for systems with limited RAM.

**Encoding errors**: Some JSON files may have encoding issues; the tool handles most cases automatically.

### Platform-Specific Notes

**Windows**: Creation time updates require administrator privileges.

**macOS**: You may need to allow the executable in Security & Privacy settings.

## Related Projects

- **[PhotoMigrator](https://github.com/jaimetur/PhotoMigrator)**: Complete Migration tool that uses GPTH 6.x.x, and has been designed to interact and manage different photos cloud services. Allows users to do an automatic migration from one photo ploud service to another or from one account to a new account of the same photo cloud service.
- **[Google Keep Exporter](https://github.com/vHanda/google-keep-exporter)**: Export Google Keep notes to Markdown

## After Migration

### Recommended Apps
- **[Immich](https://immich.app/)**: Self-hosted Google Photos alternative
- **[PhotoPrism](https://photoprism.org/)**: AI-powered photo management
- **[Syncthing](https://syncthing.net/)**: Sync photos across devices while preserving dates

## 📈 Star History
<a href="https://www.star-history.com/#Xentraxx/GooglePhotosTakeoutHelper&Date">
 <picture>
   <source media="(prefers-color-scheme: dark)" srcset="https://api.star-history.com/svg?repos=Xentraxx/GooglePhotosTakeoutHelper&type=Date&theme=dark" />
   <source media="(prefers-color-scheme: light)" srcset="https://api.star-history.com/svg?repos=Xentraxx/GooglePhotosTakeoutHelper&type=Date" />
   <img alt="Star History Chart" src="https://api.star-history.com/svg?repos=Xentraxx/GooglePhotosTakeoutHelper&type=Date" />
 </picture>
</a>

## 👥 Contributors
<a href="https://github.com/Xentraxx/GooglePhotosTakeoutHelper/graphs/contributors">
  <img src="https://contrib.rocks/image?repo=Xentraxx/GooglePhotosTakeoutHelper" width="100%"/>
</a>
