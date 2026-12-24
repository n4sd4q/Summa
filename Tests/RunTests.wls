#!/usr/bin/env wolframscript
(* Runs the test suite (math -script Tests/RunTests.wls): Tests/SummaTests.wlt; writes the result in
   Tests/RunTests.txt; exits with status 0 if every test passes. *)
reports = TestReport[FileNameJoin[{DirectoryName[$InputFileName], #}]] & /@ {"SummaTests.wlt"};
result = StringTemplate["`` passed, `` failed"][Total[#["TestsSucceededCount"] & /@ reports], Total[#["TestsFailedCount"] & /@ reports]];
Print[result];
(* the last result, with the version of Mathematica and the date: the badge of the README leads to it *)
Export[FileNameJoin[{DirectoryName[$InputFileName], "RunTests.txt"}],
  StringRiffle[{"Mathematica " <> $Version, DateString[{"Year", "-", "Month", "-", "Day"}], result}, "\n"] <> "\n", "Text"];
Scan[Print["FAILED: ", #["TestID"], "\n   expected ", #["ExpectedOutput"], "\n   got      ", #["ActualOutput"]] &,
  Flatten[Values /@ Values[#["TestsFailed"]] & /@ reports]];
Exit[If[AllTrue[reports, #["AllTestsSucceeded"] &], 0, 1]];
