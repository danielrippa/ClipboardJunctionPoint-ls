
  { script-arguments: argv, script-arguments-count: argc, script-usage, exit, get-script-current-folder } = dependency 'os.shell.Script'
  { stderr-lines, stderr } = dependency 'os.shell.IO'
  { try-get-clipboard-text } = dependency 'os.shell.Clipboard'
  { trim-whitespace } = dependency 'value.string.Whitespace'
  { folder-exists } = dependency 'os.filesystem.Folder'
  { try-create-folder-junction } = dependency 'os.filesystem.SymbolicLink'
  { build-path } = dependency 'os.filesystem.Path'

  errorlevel = 0 ; if argc is 0 => stderr-lines [ 'child-folder-name...' ] ; exit errorlevel

  errorlevel++ ; { value: text } = try-get-clipboard-text! ; if (text is void) or (text is '') => stderr 'Clipboard is empty.' ; exit errorlevel

  errorlevel++ ; folderpath = trim-whitespace text ; unless folder-exists folderpath => stderr "Folder '#folderpath' not found." ; exit errorlevel

  current-folderpath = get-script-current-folder!

  errorlevel++ ; for child-foldername in argv =>

    parent-folderpath = build-path [ folderpath, child-foldername ]
    unless folder-exists parent-folderpath => stderr "Parent folder '#parent-folderpath' not found." ; exit errorlevel

    child-folderpath = build-path [ current-folderpath, child-foldername ]
    if folder-exists child-folderpath => "Child folder path '#child-folderpath' already exists." ; exit errorlevel + 1

    { error } = try-create-folder-junction parent-folderpath, child-folderpath
    if error isnt void => stderr error.message ; exit errorlevel + 2


