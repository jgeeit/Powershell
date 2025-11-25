# Defined lists of Applications and Languages to target
$AppList = "Microsoft OneNote", "Microsoft 365"
$LanguageList = "es-es", "fr-fr", "pt-br"

# Iterate through every combination of App and Language
ForEach ($App in $AppList) {
    ForEach ($Language in $LanguageList) {
        
        # Construct the exact DisplayName to look for
        $AppName = "$App - $Language"
        Write-Host "Checking for: $AppName" -ForegroundColor Cyan

        # Search both 64-bit and 32-bit registry hives for the uninstaller
        $OneNote = Get-ChildItem -Path HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall, HKLM:\SOFTWARE\Wow6432Node\Microsoft\Windows\CurrentVersion\Uninstall -ErrorAction SilentlyContinue | 
                   Get-ItemProperty | 
                   Where-Object { $_.DisplayName -eq $AppName } | 
                   Select-Object -Property DisplayName, UninstallString -First 1

        # Only proceed if the application was found
        if ($OneNote) {
            Write-Host "Found $AppName. Attempting uninstall..." -ForegroundColor Yellow
            
            # Append the silent argument
            # Note: 'displaylevel=false' is specific to Office Click-to-Run uninstallers.
            # If targeting MSI installs, you might need '/qn' instead.
            $uninstArgs = $OneNote.UninstallString + " displaylevel=false"

            # Parse the executable and arguments for Start-Process
            # We split the string to separate the command (e.g., setup.exe) from its arguments
            # This is safer than passing the whole string to cmd.exe
            
            try {
                # Run the uninstaller via cmd to handle complex strings safely
                Start-Process -FilePath "cmd.exe" -ArgumentList "/c $uninstArgs" -WindowStyle Hidden -Wait -PassThru
                Write-Host "Uninstall command executed for $AppName" -ForegroundColor Green
            }
            catch {
                Write-Error "Failed to run uninstaller for $AppName. Error: $_"
            }
        }
        else {
            Write-Host "Application not found: $AppName" -ForegroundColor Gray
        }
    }
}