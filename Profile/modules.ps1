foreach ($moduleName in @("Tree", "PSGitAlias", "PSAdbHelper")) {
    Import-Module $moduleName -ErrorAction SilentlyContinue
}
