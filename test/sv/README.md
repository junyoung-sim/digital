```
$ make clean                                  // delete all existing test executables
$ make all                                    // compile all tests
$ make DUT_test                               // compile select DUT
$ ./DUT_test                                  // run all test cases for DUT
$ ./DUT_test +test-case=#                     // run specific test case # for DUT
$ ./DUT_test +test-case=# +dump-vcd=waves.vcd // dump waveform
```