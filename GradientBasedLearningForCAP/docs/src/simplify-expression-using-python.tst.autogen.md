

julia> true
true


julia> vars = [ "x1", "x2", "x3" ];


julia> exprs = [
          "x1 + 0",
          "0 + x2",
          "x1 * 1",
          "1 * x2",
          "x1 - x1",
          "x1^2 * x1^3",
          "Exp(Log(x1))",
          "Sin(x1)^2 + Cos(x1)^2",
          "Relu(x1)" ];


julia> out = SimplifyExpressionUsingPython( vars, exprs );

julia> @Assert( 0, IsDenseList( out ) )

julia> @Assert( 0, Length( out ) == Length( exprs ) )

julia> @Assert( 0, ForAll( out, IsString ) )

julia> @Assert( 0, out[1] == "x1" )

julia> @Assert( 0, out[2] == "x2" )

julia> @Assert( 0, out[3] == "x1" )

julia> @Assert( 0, out[4] == "x2" )

julia> @Assert( 0, out[5] == "0" )

julia> @Assert( 0, out[6] in [ "x1**5", "x1^5" ] )

julia> @Assert( 0, out[8] in [ "1", "1.0" ] )

julia> exprs2 = [ "Diff( [\"x1\"], \"x1^2\", 1 )( [x1] )", "x1 + 0" ];

julia> out2 = SimplifyExpressionUsingPython( ["x1"], exprs2 );

julia> @Assert( 0, out2[1] == exprs2[1] )

julia> @Assert( 0, out2[2] == "x1" )

julia> RandSeed = 12345;

julia> RandomSource( IsMersenneTwister, RandSeed );

julia> ops = [ "+", "-", "*" ];

julia> rand_exprs = List( (1):(20), i ->
          @Concatenation(
            "(",
            Random( vars ),
            Random( ops ),
            StringGAP( Random( [ 0, 1, 2, 3 ] ) ),
            ")",
            Random( ops ),
            "(",
            Random( vars ),
            Random( ops ),
            "0",
            ")" ) );

julia> rand_out = SimplifyExpressionUsingPython( vars, rand_exprs );

julia> @Assert( 0, Length( rand_out ) == Length( rand_exprs ) )

julia> @Assert( 0, ForAll( rand_out, IsString ) )
