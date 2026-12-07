[examples of all test cases]
./01_sim +test_use_vec1 +define+TC1
./01_sim +test_use_vec1 +define+TC2
./01_sim +test_use_vec2 +define+TC1
./01_sim +test_use_vec2 +define+TC2
./01_sim +test_use_vec3 +define+TC1
./01_sim +test_use_vec3 +define+TC2
./01_sim +test_use_vec4 +define+TC1
./01_sim +test_use_vec4 +define+TC2
./01_sim +test_use_vec5 +define+TC1
./01_sim +test_use_vec5 +define+TC2

[examples of debug test_use_vec1 case with test case 2(unknown value @7]
./01_sim +test_use_vec1 +define+TC2 +define+SHW_PSMSG=0 +define+FL_STPSIM=1
./01_sim +test_use_vec1 +define+TC2 +define+SHW_PSMSG=1 +define+FL_STPSIM=0
./01_sim +test_use_vec1 +define+TC2 +define+SHW_PSMSG=1 +define+FL_STPSIM=1
./01_sim +test_use_vec1 +define+TC2 +define+SHW_PSMSG=1 +define+FL_STPSIM=1 +define+USE_FSDB +FSDB
./01_sim +test_use_vec1 +define+TC2 +define+SHW_PSMSG=1 +define+FL_STPSIM=1 +define+USE_VCD +VCD

[example  of test vectors from DPI-C generate]
./01_sim +test_use_vec1 +define+TC1 +define+USE_DPI

[run file io and dpi-c regression for test coverage(std+allops)]
./05_regrun

[grep warning/fail/pass message in all log files]
./06_regrpt
