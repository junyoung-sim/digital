logic        reset;
logic        en;
logic [31:0] d;
logic [31:0] q;

task test_case_1_random();
  t.test_case_begin( "test_case_1_random" );

  q = 'x;

  for(int i = 0; i < 10000; i++) begin
    
    reset = 1'($urandom(t.seed));
    en    = 1'($urandom(t.seed));
    d     = 32'($urandom(t.seed));

    check(reset, en, d, q);

    q = (reset ? 0 : (en ? d : q));

  end

endtask
