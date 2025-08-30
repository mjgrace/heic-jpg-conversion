# Define the source folder containing HEIC files
$SourceFolder = "." # Replace with your actual path

# Define the target folder for converted JPG files
$TargetFolder = $args[0] # Replace with your actual path

# Define the archive folder for original HEIC files
$HeicArchiveFolder = "$TargetFolder\HEIC"

# Ensure ImageMagick is installed and accessible (e.g., added to PATH environment variable).
# If not, you'll need to install it first.
# For example, using WinGet: winget install ImageMagick.Q16-HDRI.

# Create the archive folder if it doesn't exist
if (-not (Test-Path $HeicArchiveFolder)) {
    New-Item -ItemType Directory -Path $HeicArchiveFolder | Out-Null
}

# Get all HEIC files in the source folder
Get-ChildItem -Path $SourceFolder -Filter *.heic | ForEach-Object {
    $HeicFile = $_.FullName
    $HeicXmpFile = $_.FullName + ".xmp"
    $JpgFileName = $_.BaseName + ".jpg" # Get filename without extension and add .jpg
    $JpgFilePath = Join-Path $TargetFolder $JpgFileName

    # Convert HEIC to JPG using ImageMagick's 'magick' command with quality setting
    # You can adjust the -quality value (0-100) as needed
    magick "$HeicFile" -quality 95 "$JpgFilePath" 

    Write-Host "Converted: $($HeicFile) to $($JpgFilePath)"

    # Move the original HEIC file to the archive folder
    Move-Item -Path $HeicFile -Destination $HeicArchiveFolder -Force
    Write-Host "Archived: $($HeicFile) to $($HeicArchiveFolder)"
    if (Test-Path $HeicXmpFile -PathType Leaf) {
        Move-Item -Path $HeicXmpFile -Destination $HeicArchiveFolder -Force
        Write-Host "Archived: $($HeicXmpFile) to $($HeicArchiveFolder)"
    }    
}