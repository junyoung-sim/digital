logic        reset;
logic        en;
logic [31:0] d;
logic [31:0] q;

task test_case_1_random();
  t.test_case_begin( "test_case_1_random" );

  q = 0;

  for(int i = 0; i < 10; i++) begin
    
    en = 1'($urandom(t.seed));
    d  = 32'($urandom(t.seed));

    check(en, d, q);

    q = (en ? d : q);

  end

endtask
