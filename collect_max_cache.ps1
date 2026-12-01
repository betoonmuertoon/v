# ============================================================
# MAX — сбор уже просмотренных фото/видео из кэша на компьютере
# Зачем: если кнопки Скачать в просмотрщике нет, открой каждое
# видео в MAX до конца один раз (можно тем же автокликером,
# только стрелкой Вправо), а потом запусти этот скрипт:
# правый клик по файлу -> Выполнить с помощью PowerShell.
# Скрипт сам найдёт папки MAX в AppData, соберёт все .mp4/.jpg/.png
# крупнее 50 КБ в папку MAX_media на рабочем столе и сделает ZIP.
# Этот ZIP и пришли в чат одним файлом.
# ============================================================

$dest = Join-Path ([Environment]::GetFolderPath('Desktop')) 'MAX_media'
New-Item -ItemType Directory -Force -Path $dest | Out-Null

$roots = @(
    "$env:APPDATA",
    "$env:LOCALAPPDATA"
)

$count = 0
foreach ($root in $roots) {
    Get-ChildItem -Path $root -Directory -ErrorAction SilentlyContinue |
        Where-Object { $_.Name -match 'max|vk|oneme' } |
        ForEach-Object {
            Get-ChildItem -Path $_.FullName -Recurse -File -ErrorAction SilentlyContinue |
                Where-Object { $_.Extension -in '.mp4','.mov','.jpg','.jpeg','.png','.webp' -and $_.Length -gt 50000 } |
                ForEach-Object {
                    $target = Join-Path $dest $_.Name
                    if (Test-Path $target) { $target = Join-Path $dest ("{0}_{1}{2}" -f $_.BaseName, $count, $_.Extension) }
                    Copy-Item $_.FullName $target -ErrorAction SilentlyContinue
                    $count++
                }
        }
}

Write-Host "Собрано файлов: $count в папку $dest"
if ($count -gt 0) {
    $zip = Join-Path ([Environment]::GetFolderPath('Desktop')) 'MAX_media.zip'
    Compress-Archive -Path "$dest\*" -DestinationPath $zip -Force
    Write-Host "Архив готов: $zip — его и пришли в чат."
} else {
    Write-Host 'Ничего не нашлось: сначала открой видео в MAX до конца, чтобы они попали в кэш, и запусти скрипт ещё раз.'
}
Read-Host 'Нажми Enter для выхода'
