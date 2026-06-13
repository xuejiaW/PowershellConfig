function Switch-Folder-To-DropboxIgnoreState {
    $folderPath = $args[0].TrimEnd("\")
    Set-Content -Path $folderPath -Stream com.dropbox.ignored -Value 1
}

function Switch-Folder-To-DropboxSyncState {
    $folderPath = $args[0].TrimEnd("\")
    Clear-Content -Path $folderPath -Stream com.dropbox.ignored
}

New-Alias -Name dropboxignore -Value Switch-Folder-To-DropboxIgnoreState -Force
New-Alias -Name dropboxsync -Value Switch-Folder-To-DropboxSyncState -Force

function Move-AnkiAudio {
    $source = "$env:LOCALAPPDATA\Programs\Anki\"
    $profileName = if ($env:ANKI_PROFILE_NAME) { $env:ANKI_PROFILE_NAME } else { "User 1" }
    $destination = Join-Path $env:APPDATA "Anki2\$profileName\collection.media"

    Get-ChildItem -Path $source -Filter *.mp3 -Recurse |
        Move-Item -Destination $destination
}
