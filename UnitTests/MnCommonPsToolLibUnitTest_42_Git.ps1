#!/usr/bin/env pwsh

Import-Module -NoClobber -Name "MnCommonPsToolLib.psm1"; Set-StrictMode -Version Latest; trap [Exception] { StdErrHandleExc $_; }

function UnitTest_Git(){
  OutProgress (ScriptGetCurrentFuncName);
  #
  GitDisableAutoCrLf; # on git for windows initial settings are systemwide AutoCrLf which produces problems.
  #
  Assert ((GitExtractAttrsFromUrl "https://github.com/mniederw/MnCommonPsToolLib").Branch            -eq "");
  Assert ((GitExtractAttrsFromUrl "https://github.com/mniederw/MnCommonPsToolLib").Repo              -eq "mniederw/MnCommonPsToolLib");
  Assert ((GitExtractAttrsFromUrl "https://github.com/mniederw/MnCommonPsToolLib").RepoUrl           -eq "https://github.com/mniederw/MnCommonPsToolLib");
  Assert ((GitExtractAttrsFromUrl "https://github.com/mniederw/MnCommonPsToolLib#MyBranch").Branch   -eq "MyBranch");
  Assert ((GitExtractAttrsFromUrl "https://github.com/mniederw/MnCommonPsToolLib#MyBranch").Repo     -eq "mniederw/MnCommonPsToolLib");
  Assert ((GitExtractAttrsFromUrl "https://github.com/mniederw/MnCommonPsToolLib#MyBranch").RepoUrl  -eq "https://github.com/mniederw/MnCommonPsToolLib");
  Assert ((GitExtractAttrsFromUrl "https://github.com/mniederw/MnCommonPsToolLib//").Branch          -eq "");
  Assert ((GitExtractAttrsFromUrl "https://github.com/mniederw/MnCommonPsToolLib#MyBranch/").Branch  -eq "MyBranch");
  Assert ((GitReadDefaultBranchFromUrl "https://github.com/mniederw/MnCommonPsToolLib")              -eq "main");
  Assert ((GitReadDefaultBranchFromUrl "https://github.com/mniederw/MnCommonPsToolLib#MyBranch")     -eq "main");
  Assert ((GitReadDefaultBranchFromUrl "https://github.com/mniederw/MnCommonPsToolLib//")            -eq "main");
  Assert ((GitReadDefaultBranchFromUrl "https://github.com/mniederw/MnCommonPsToolLib#MyBranch/")    -eq "main");
  [String] $d = DirCreateTemp;
  [String] $repoDir1 = (FsEntryGetAbsolutePath "$d/mniederw/MnCommonPsToolLib#main/");
  [String] $repoDir2 = "$repoDir1/../MnCommonPsToolLib#trunk/";
  [String] $repoDir3 = "$repoDir1/../MnCommonPsToolLib/";
  Assert ((GitBuildLocalDirFromUrl $d "https://github.com/mniederw/MnCommonPsToolLib") -eq (FsEntryGetAbsolutePath "$d/mniederw/MnCommonPsToolLib/"));
  Assert ((GitBuildLocalDirFromUrl $d "https://github.com/mniederw/MnCommonPsToolLib#main") -eq $repoDir1);
  GitCmd "Clone"        $d "https://github.com/mniederw/MnCommonPsToolLib#main";
  GitCmd "Fetch"        $d "https://github.com/mniederw/MnCommonPsToolLib#main";
  GitCmd "Pull"         $d "https://github.com/mniederw/MnCommonPsToolLib#main";
  GitCmd "CloneOrPull"  $d "https://github.com/mniederw/MnCommonPsToolLib#main";
  GitCmd "CloneOrFetch" $d "https://github.com/mniederw/MnCommonPsToolLib#main";
  GitCmd "Revert"       $d "https://github.com/mniederw/MnCommonPsToolLib#main";
  GitCloneOrPullUrls @( "https://github.com/mniederw/MnCommonPsToolLib#main", "https://github.com/mniederw/MnCommonPsToolLib#trunk", "https://github.com/mniederw/MnCommonPsToolLib" ) $d;
  Assert ((GitShowUrl $repoDir1            ) -eq "https://github.com/mniederw/MnCommonPsToolLib");
  Assert ((GitShowUrl $repoDir2            ) -eq "https://github.com/mniederw/MnCommonPsToolLib");
  Assert ((GitShowUrl $repoDir3            ) -eq "https://github.com/mniederw/MnCommonPsToolLib");
  Assert ((GitShowUrl $repoDir1 $true      ) -eq "https://github.com/mniederw/MnCommonPsToolLib");
  Assert ((GitShowUrl $repoDir2 $true      ) -eq "https://github.com/mniederw/MnCommonPsToolLib#trunk");
  Assert ((GitShowUrl $repoDir3 $true      ) -eq "https://github.com/mniederw/MnCommonPsToolLib");
  Assert ((GitShowUrl $repoDir1 $true $true) -eq "https://github.com/mniederw/MnCommonPsToolLib#main");
  Assert ((GitShowUrl $repoDir2 $true $true) -eq "https://github.com/mniederw/MnCommonPsToolLib#trunk");
  Assert ((GitShowUrl $repoDir3 $true $true) -eq "https://github.com/mniederw/MnCommonPsToolLib#main");
  Assert ((GitShowRemoteName $repoDir1) -eq "origin");
  Assert ((GitShowRepo $repoDir1) -eq "mniederw/MnCommonPsToolLib");
  Assert ((GitShowBranch $repoDir1) -eq "main");
  Assert ((StringMakeNonNull (GitShowChanges $repoDir1)) -eq "");
  Assert (GitBranchList $repoDir1).Contains("origin/trunk");
  Assert (GitBranchExists $repoDir1 "origin/trunk");
  GitSwitch $repoDir1 "trunk";
  GitAdd "$repoDir1/Readme.txt";
  try{
    [Boolean] $hasNoConflicts = GitMerge $repoDir1 "main"; OutVerbose "GitMerge($repoDir1) hasNoConflicts=$hasNoConflicts";
  }catch{
    # 2024-03 on github action we get: failed with rc=128  Committer identity unknown *** Please tell me who you are.
    #   To set your account's default identity run:  git config --global user.email "you@example.com"; git config --global user.name "Your Name";
    #   Omit --global to set the identity only in this repository. fatal: empty ident name (for <runner@fv-az1538-315.upsp13a5k4ou3ds4kr34xzh2lh.cx.internal.cloudapp.net>) not allowed
    OutWarning "Warning: Ignore exceptions for GitMerge (probably on github action) because probably missing committer name: $_ ";
  }
  GitListCommitComments "$repoDir1/tmp/" $repoDir1;
  GitAssertAutoCrLfIsDisabled;
  if( "TEST_THIS_IS_NOT_NESSESSARY" -eq "" ){ GitSetGlobalVar "mygitglobalvar" "myvalue"; }
  GitInitGlobalConfig;
  # TODO LATER NOT YET IMPLEMENTED GitBranchRecreate ( [String] $repoUrlWithFromBranch, [String] $toBranch )
  DirDelete $d;
}
UnitTest_Git;
