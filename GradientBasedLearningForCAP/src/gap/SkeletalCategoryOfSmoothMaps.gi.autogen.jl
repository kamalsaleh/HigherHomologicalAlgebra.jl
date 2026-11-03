# SPDX-License-Identifier: GPL-2.0-or-later
# GradientBasedLearningForCAP: Gradient Based Learning via Category Theory
#
# Implementations
#

##
@InstallValueConst( GradientBasedLearningForCAP,
  @rec( MOD = "basic" ) ); # || train

##
@InstallGlobalFunction( SkeletalCategoryOfSmoothMaps,
  
  function ( )
    local name, Smooth, reals;
    
    name = "SkeletalSmoothMaps";
    
    Smooth = CreateCapCategory( name,
                  IsSkeletalCategoryOfSmoothMaps,
                  IsObjectInSkeletalCategoryOfSmoothMaps,
                  IsMorphismInSkeletalCategoryOfSmoothMaps,
                  IsCapCategoryTwoCell
                 ; overhead = false
                  );
    
    #Smooth.is_computable = false;
    
    SetIsCartesianCategory( Smooth, true );
    SetIsStrictMonoidalCategory( Smooth, true );
    SetIsSymmetricMonoidalCategory( Smooth, true );
    SetIsLinearCategoryOverCommutativeSemiring( Smooth, true );
    
    ##
    
    reals = DummyField( );
    
    reals.Name = "Reals";
    
    # or IsFloat
    reals.SemiringElementFilter = IsRingElement;
    
    # or Float
    reals.interpret_rationals_func = IdFunc;
    
    SetCommutativeSemiringOfLinearCategory( Smooth, reals );
    
    ##
    AddObjectConstructor( Smooth,
      
      function ( Smooth, n )
        
        return CreateCapCategoryObjectWithAttributes( Smooth,
                    RankOfObject, n );
        
    end );
    
    ##
    AddObjectDatum( Smooth,
      
      function ( Smooth, V )
        
        return RankOfObject( V );
        
    end );
    
    ##
    AddIsWellDefinedForObjects( Smooth,
      
      function ( Smooth, V )
        
        return RankOfObject( V ) >= 0;
        
    end );
    
    ##
    AddIsEqualForObjects( Smooth,
      
      function ( Smooth, U, V )
        
        return RankOfObject( U ) == RankOfObject( V );
        
    end );
    
    # f:R^m -> R^n is defined by a list of functions [f_1:R^m -> R, ..., f_n:R^m -> R]
    AddMorphismConstructor( Smooth,
      
      function ( Smooth, source, datum, target )
        
        @Assert( 0, Length( datum ) == 2 && ForAll( datum, IsFunction ) );
        
        return CreateCapCategoryMorphismWithAttributes( Smooth,
                    source, target,
                    Map, datum[1],
                    JacobianMatrix, datum[2] );
        
    end );
    
    ##
    AddMorphismDatum( Smooth,
      
      function ( Smooth, f )
        
        return PairGAP( Map( f ), JacobianMatrix( f ) );
        
    end );
    
    ##
    AddIsWellDefinedForMorphisms( Smooth,
      
      function ( Smooth, f )
        
        return IsFunction( Map( f ) ) && IsFunction( JacobianMatrix( f ) );
        
    end );
    
    ##
    AddIsCongruentForMorphisms( Smooth,
      
      function ( Smooth, f, g )
        local rank_S, random_inputs, compare_maps, compare_jacobian_matrices;
        
        # DisplayString operation applies both maps on dummy inputs
        if (DisplayString( f ) == DisplayString( g ))
          
          return true;
          
        else
          
          # If the DisplayString check fails, we do numerical tests
          rank_S = RankOfObject( Source( f ) );
          
          random_inputs = List( (1):(1000), i -> List( (1):(rank_S), j -> 0.01 * Random( (1):(100) ) ) );
          
          compare_maps =
            ForAll( random_inputs, x -> ForAll( ListN( Eval( f, x ), Eval( g, x ), ( a, b ) -> AbsoluteValue(a - b) < 1.e-6 ), IdFunc ) );
          
          compare_jacobian_matrices =
            ForAll( random_inputs, x -> ForAll( ListN( EvalJacobianMatrix( f, x ), EvalJacobianMatrix( g, x ), ( a, b ) -> AbsoluteValue( Sum(a - b) ) < 1.e-6 ), IdFunc ) );
          
          @Info( InfoWarning, 2, "Based on numerical tests with 1000 random inputs and error tolerance 1.e-6, the output seems to be:" );
          
          return compare_maps && compare_jacobian_matrices;
          
        end;
        
    end );
    
    ##
    AddIsEqualForMorphisms( Smooth,
      
      function ( Smooth, f, g )
        
        return DisplayString( f ) == DisplayString( g );
        
    end );
    
    ##
    AddIdentityMorphism( Smooth,
      
      function ( Smooth, A )
        local rank_A, map, jacobian_matrix;
        
        rank_A = RankOfObject( A );
        
        map = x -> x;
        
        jacobian_matrix = x -> IdentityMat( rank_A );
        
        return MorphismConstructor( Smooth, A, PairGAP( map, jacobian_matrix ), A );
        
    end );
    
    ##       f        g
    ## R^s ----> R^m ----> R^t
    ##
    ## J(gof)_[x] == J(g)_[f(x)] * J(f)_[x] where * is the usual matrix multiplication
    ##
    AddPreCompose( Smooth,
      
      function ( Smooth, f, g )
        local rank_Sf, rank_Tf, rank_Sg, rank_Tg, map, jacobian_matrix;
         
        rank_Sf = RankOfObject( Source( f ) );
        rank_Tf = RankOfObject( Target( f ) );
        
        rank_Sg = RankOfObject( Source( g ) );
        rank_Tg = RankOfObject( Target( g ) );
        
        @Assert( 0, rank_Tf == rank_Sg );
        
        map = x -> Map( g )( Map( f )( x ) );
        
        # chain rule for jacobian matrices
        jacobian_matrix = x -> MultiplyMatrices( rank_Tg, JacobianMatrix( g )( Map( f )( x ) ), rank_Sg, rank_Tf, JacobianMatrix( f )( x ), rank_Sf );
        
        return MorphismConstructor( Smooth, Source( f ), PairGAP( map, jacobian_matrix ), Target( g ) );
        
    end );
    
    ##
    AddSumOfMorphisms( Smooth,
      
      function ( Smooth, S, morphisms, T )
        local map, jacobian_matrix;
        
        map = x -> Sum( morphisms, f -> Map( f )( x ) );
        
        jacobian_matrix = x -> Sum( morphisms, f -> JacobianMatrix( f )( x ) );
        
        return MorphismConstructor( Smooth, S, PairGAP( map, jacobian_matrix ), T );
        
    end );
    
    ##
    AddAdditiveInverseForMorphisms( Smooth,
      
      function ( Smooth, f )
        local map, jacobian_matrix;
        
        map = x -> -Map( f )( x );
        
        jacobian_matrix = x -> -JacobianMatrix( f )( x );
        
        return MorphismConstructor( Smooth, Source( f ), PairGAP( map, jacobian_matrix ), Target( f ) );
        
    end );
    
    ##
    AddSubtractionForMorphisms( Smooth,
      
      function ( Smooth, f, g )
        local map, jacobian_matrix;
        
        map = x -> Map( f )( x ) - Map( g )( x );
        
        jacobian_matrix = x -> JacobianMatrix( f )( x ) - JacobianMatrix( g )( x );
        
        return MorphismConstructor( Smooth, Source( f ), PairGAP( map, jacobian_matrix ), Target( f ) );
        
    end );
    
    ## f, g: R^m -> R^n
    ##
    ## J_fg(x) == Diag(g_1(x), g_2(x), ..., g_n(x)) * J_f(x) + Diag(f_1(x), f_2(x), ..., f_n(x)) * J_g(x)
    ##
    AddMultiplicationForMorphisms( Smooth,
      
      function ( Smooth, f, g )
        local rank_S, rank_T, map, jacobian_matrix;
        
        rank_S = RankOfObject( Source( f ) );
        rank_T = RankOfObject( Target( f ) );
        
        map = x -> ListN( Map( f )( x ), Map( g )( x ), ( a, b ) -> a * b );
        
        jacobian_matrix =
          x -> MultiplyMatrices( rank_T, DiagonalMat( Map( g )( x ) ), rank_T, rank_T, JacobianMatrix( f )( x ), rank_S ) +
                MultiplyMatrices( rank_T, DiagonalMat( Map( f )( x ) ), rank_T, rank_T, JacobianMatrix( g )( x ), rank_S );
        
        return MorphismConstructor( Smooth, Source( f ), PairGAP( map, jacobian_matrix ), Target( f ) );
        
    end );
     
    ##
    AddSimplifyMorphism( Smooth,
      
      function ( Smooth, f, i )
        local S, T, rank_S, rank_T, vars, all, map, jacobian_matrix;
        
        S = Source( f );
        T = Target( f );
        
        rank_S = RankOfObject( S );
        rank_T = RankOfObject( T );
        
        vars = List( (1):(rank_S), i -> @Concatenation( "x", StringGAP( i ) ) );
        
        all = List( @Concatenation( Eval( f ), @Concatenation( EvalJacobianMatrix( f ) ) ), StringGAP );
        
        all = SimplifyExpressionUsingPython( vars, all );
        
        map = AsFunction( Expression( vars, @Concatenation( "[", JoinStringsWithSeparator( all[(1):(rank_T)], ", " ), "]" ) ) );
        
        jacobian_matrix =
          AsFunction( Expression( vars,
            @Concatenation(
            "[",
            JoinStringsWithSeparator(
              List( (0):(rank_T - 1), i -> @Concatenation( "[", JoinStringsWithSeparator( all[(rank_T + i * rank_S + 1):(rank_T + ( i + 1 ) * rank_S)], ", " ), "]" ) ), ", " ),
            "]" ) ) );
        
        return MorphismConstructor( Smooth, S, PairGAP( map, jacobian_matrix ), T );
        
    end );
    
    ##
    AddZeroMorphism( Smooth,
      
      function ( Smooth, S, T )
        local rank_S, rank_T, maps, jacobian_matrix;
        
        rank_S = RankOfObject( S );
        rank_T = RankOfObject( T );
        
        maps = x -> ListWithIdenticalEntries( rank_T, 0 );
        
        jacobian_matrix = x -> ListWithIdenticalEntries( rank_T, ListWithIdenticalEntries( rank_S, 0 ) );
        
        return MorphismConstructor( Smooth, S, PairGAP( maps, jacobian_matrix ), T );
        
    end );
    
    AddMultiplyWithElementOfCommutativeSemiringForMorphisms( Smooth,
      
      function ( Smooth, a, f )
        local map, jacobian_matrix;
        
        map = x -> a * Map( f )( x );
        
        jacobian_matrix = x -> a * JacobianMatrix( f )( x );
        
        return MorphismConstructor( Smooth, Source( f ), PairGAP( map, jacobian_matrix ), Target( f ) );
        
    end );
    
    ## Products
    AddDirectProduct( Smooth,
      
      function ( Smooth, L )
        
        return ObjectConstructor( Smooth, Sum( L, V -> RankOfObject( V ) ) );
        
    end );
    
    ##
    AddProjectionInFactorOfDirectProductWithGivenDirectProduct( Smooth,
      
      function ( Smooth, L, i, S )
        local T, rank_S, rank_T, index, map, jacobian_matrix;
        
        T = L[i];
        
        rank_S = RankOfObject( S );
        rank_T = RankOfObject( T );
        
        index = Sum( (1):(i - 1), j -> RankOfObject( L[j] ) );
        
        map = x -> List( (1):(rank_T), i -> x[index + i] );
        
        jacobian_matrix =
          x -> List( (1):(rank_T),
            i -> List( (1):(rank_S),
              j -> KroneckerDelta( j, index + i ) ) );
        
        return MorphismConstructor( Smooth, S, PairGAP( map, jacobian_matrix ), T );
        
    end );
    
    ##
    AddUniversalMorphismIntoDirectProductWithGivenDirectProduct( Smooth,
      
      function ( Smooth, D, test_object, tau, T )
        local map, jacobian_matrix;
        
        map = x -> @Concatenation( List( tau, f -> Map( f )( x ) ) );
        
        jacobian_matrix = x -> @Concatenation( List( tau, f -> JacobianMatrix( f )( x ) ) );
        
        return MorphismConstructor( Smooth, test_object, PairGAP( map, jacobian_matrix ), T );
        
    end );
    
    ##
    AddDirectProductOnMorphismsWithGivenDirectProducts( Smooth,

      function ( Smooth, S, f, g, T )
        
        return DirectProductFunctorialWithGivenDirectProducts( Smooth,
                    S,
                    PairGAP( Source( f ), Source( g ) ),
                    PairGAP( f, g ),
                    PairGAP( Target( f ), Target( g ) ),
                    T );
        
    end );
    
    ##
    AddDirectProductFunctorialWithGivenDirectProducts( Smooth,
      
      function ( Smooth, S, source_diagram, L, target_diagram, T )
        local ranks_S, ranks_T, n, indices, map, jacobian_matrix;
        
        ranks_S = List( source_diagram, A -> RankOfObject( A ) );
        ranks_T = List( target_diagram, A -> RankOfObject( A ) );
        
        n = Length( L );
        
        indices = List( (0):(n), i -> Sum( (1):(i), j -> ranks_S[j] ) );
        
        map =
          x -> @Concatenation( List( (1):(n), i ->
                  Map( L[i] )( List( (1):(ranks_S[i]), j -> x[indices[i] + j] ) ) ) );
        
        jacobian_matrix =
          x -> @Concatenation(
                  List( (1):(n), i ->
                    ListN(
                      ListWithIdenticalEntries( ranks_T[i], ListWithIdenticalEntries( indices[i], 0 ) ),
                      JacobianMatrix( L[i] )( List( (1):(ranks_S[i]), j -> x[indices[i] + j] ) ),
                      ListWithIdenticalEntries( ranks_T[i], ListWithIdenticalEntries( indices[n + 1] - indices[i] - ranks_S[i], 0 ) ),
                          ( l, m, r ) -> @Concatenation( l, m, r ) ) ) );
        
        return MorphismConstructor( Smooth, S, PairGAP( map, jacobian_matrix ), T );
        
    end );
    
    ##
    AddMorphismBetweenDirectProductsWithGivenDirectProducts( Smooth,
      
      function ( Smooth, S, diagram_S, F, diagram_T, T )
        local m, n, ranks_S, ranks_T, indices, map, jacobian_matrix;
        
        m = Length( diagram_S );
        n = Length( diagram_T );
        
        ranks_S = List( diagram_S, RankOfObject );
        ranks_T = List( diagram_T, RankOfObject );
        
        indices = List( (0):(m), i -> Sum( (1):(i), j -> ranks_S[j] ) );
        
        map =
          x -> @Concatenation(
                  List( (1):(n),
                    function ( i )
                      local j, index;
                      
                      j = F[1][i] + 1;
                      
                      index = indices[j];
                      
                      return Map( F[2][i] )( List( (1):(ranks_S[j]), k -> x[index + k] ) );
                      
                  end ) );
        
        jacobian_matrix =
          x ->  @Concatenation(
                  List( (1):(n), i ->
                    CallFuncList(
                      ListN,
                        @Concatenation(
                          List( (1):(m),
                            function ( j )
                              local index;
                              
                              index = indices[j];
                              
                              if (j == F[1][i] + 1)
                                  return JacobianMatrix( F[2][i] )( List( (1):(ranks_S[j]), k -> x[index + k] ) );
                              else
                                  return ListWithIdenticalEntries( ranks_T[i], ListWithIdenticalEntries( ranks_S[j], 0 ) );
                              end;
                              
                            end ), [ Concatenation ] ) ) ) );
        
        return MorphismConstructor( Smooth, S, PairGAP( map, jacobian_matrix ), T );
        
    end );
    
    ##
    AddCartesianAssociatorRightToLeftWithGivenDirectProducts( Smooth,
      
      function ( Smooth, S_x_UxT, S, U, T, SxU_x_T )
        
        return IdentityMorphism( Smooth, S_x_UxT );
        
    end );
    
    ##
    AddCartesianAssociatorLeftToRightWithGivenDirectProducts( Smooth,
      
      function ( Smooth, SxU_x_T, S, U, T, S_x_UxT )
        
        return IdentityMorphism( Smooth, SxU_x_T );
        
    end );
    
    ##
    AddCartesianLeftUnitorWithGivenDirectProduct( Smooth,
      
      function ( Smooth, S, IxS )
        
        return IdentityMorphism( Smooth, S );
        
    end );
    
    AddCartesianLeftUnitorInverseWithGivenDirectProduct( Smooth,
      
      function ( Smooth, S, IxS )
        
        return IdentityMorphism( Smooth, S );
        
    end );
    
    AddCartesianRightUnitorWithGivenDirectProduct( Smooth,
      
      function ( Smooth, S, SxI )
        
        return IdentityMorphism( Smooth, S );
        
    end );
    
    AddCartesianRightUnitorInverseWithGivenDirectProduct( Smooth,
      
      function ( Smooth, S, SxI )
        
        return IdentityMorphism( Smooth, S );
        
    end );
    
    ##
    AddIsTerminal( Smooth,
      
      function ( Smooth, S )
        
        return RankOfObject( S ) == 0;
        
    end );
    
    ##
    AddTerminalObject( Smooth,
      
      function ( Smooth )
        
        return ObjectConstructor( Smooth, 0 );
        
    end );
    
    ##
    AddUniversalMorphismIntoTerminalObjectWithGivenTerminalObject( Smooth,
      
      function ( Smooth, S, T )
        
        return MorphismConstructor( Smooth, S, PairGAP( [ ], [ ] ), T );
        
    end );
    
    ##
    AddCartesianBraidingWithGivenDirectProducts( Smooth,
      
      function ( Smooth, SxT, S, T, TxS )
        local rank_A, rank_B, map, id_mat, jacobian_matrix;
        
        rank_A = RankOfObject( S );
        
        rank_B = RankOfObject( T );
        
        map = x -> @Concatenation( x[(rank_A + 1):(rank_A + rank_B)], x[(1):(rank_A)] );
        
        id_mat = DiagonalMat( ListWithIdenticalEntries( rank_A + rank_B, 1 ) );
        
        jacobian_matrix = x -> @Concatenation( id_mat[(rank_A + 1):(rank_A + rank_B)], id_mat[(1):(rank_A)] );
        
        return MorphismConstructor( Smooth, SxT, PairGAP( map, jacobian_matrix ), TxS );
        
    end );
    
    ##
    AddCartesianBraidingInverseWithGivenDirectProducts( Smooth,
      
      function ( Smooth, SxT, S, T, TxS )
        
        return CartesianBraidingWithGivenDirectProducts( Smooth, TxS, T, S, SxT );
        
    end );
    
    ## Monoidal Structure
    ##
    AddTensorUnit( Smooth,
      
      function ( Smooth )
        
        return TerminalObject( Smooth );
        
    end );
    
    ##
    AddTensorProductOnObjects( Smooth,
      
      function ( Smooth, S, T )
        
        return DirectProduct( Smooth, [ S, T ] );
        
    end );
    
    ##
    AddTensorProductOnMorphismsWithGivenTensorProducts( Smooth,
      
      function ( Smooth, SxA, f, g, TxB )
        
        return DirectProductOnMorphismsWithGivenDirectProducts( Smooth, SxA, f, g, TxB );
        
    end );
    
    ##
    AddAssociatorRightToLeftWithGivenTensorProducts( Smooth,
      
      function ( Smooth, S_x_UxT, S, U, T, SxU_x_T )
        
        return IdentityMorphism( Smooth, S_x_UxT );
        
    end );
    
    ##
    AddAssociatorLeftToRightWithGivenTensorProducts( Smooth,
      
      function ( Smooth, SxU_x_T, S, U, T, S_x_UxT )
        
        return IdentityMorphism( Smooth, SxU_x_T );
        
    end );
    
    ##
    AddLeftUnitorWithGivenTensorProduct( Smooth,
      
      function ( Smooth, A, IxA )
        
        return IdentityMorphism( Smooth, A );
        
    end );
    
    ##
    AddLeftUnitorInverseWithGivenTensorProduct( Smooth,
      
      function ( Smooth, A, IxA )
        
        return IdentityMorphism( Smooth, A );
        
    end );
    
    ##
    AddRightUnitorWithGivenTensorProduct( Smooth,
      
      function ( Smooth, A, AxI )
        
        return IdentityMorphism( Smooth, A );
        
    end );
    
    ##
    AddRightUnitorInverseWithGivenTensorProduct( Smooth,
      
      function ( Smooth, A, AxI )
        
        return IdentityMorphism( Smooth, A );
        
    end );
    
    ##
    AddBraidingWithGivenTensorProducts( Smooth,
      
      function ( Smooth, SxT, S, T, TxS )
        
        return CartesianBraidingWithGivenDirectProducts( Smooth, SxT, S, T, TxS );
        
    end );
    
    ##
    AddBraidingInverseWithGivenTensorProducts( Smooth,
      
      function ( Smooth, SxT, S, T, TxS )
        
        return CartesianBraidingInverseWithGivenDirectProducts( Smooth, SxT, S, T, TxS );
        
      end );
    
    ##
    ## f: R^m -> R^n, J_f in R^[nxm]
    ##
    ## Df: R^m x R^n -> R^m,  (x,    y) ----> y    *  J_f(x)
    ##
    ##                         R^1xm R^1xn    R^1xn   R^[n x m]
    AddReverseDifferentialWithGivenObjects( Smooth,
      
      function ( Smooth, source, f, target )
        local rank_S, rank_T, map;
        
        rank_S = RankOfObject( Source( f ) );
        rank_T = RankOfObject( Target( f ) );
        
        map = x -> MultiplyMatrices(
                      1, [ x[(rank_S + 1):(rank_S + rank_T)] ], rank_T,
                      rank_T, JacobianMatrix( f )( x[(1):(rank_S)] ), rank_S )[1];
        
        return SmoothMap( Smooth, source, map, target, false );
        
    end );
    
    ##
    AddReverseDifferential( Smooth,
      
      function ( Smooth, f )
        local source, target;
        
        source = DirectProduct( Smooth, PairGAP( Source( f ), Target( f ) ) );
        target = Source( f );
        
        return ReverseDifferentialWithGivenObjects( Smooth, source, f, target );
        
    end );
    
    ##
    AddRandomMorphismWithFixedSourceAndRangeByInteger( Smooth,
      
      function ( Smooth, S, T, n )
        local rank_S, rank_T, constants, l, l1, l2;
        
        rank_S = RankOfObject( S );
        rank_T = RankOfObject( T );
        
        if (n <= 0)
          
          constants = List( (1):(rank_T), i -> 0.001 * Random( (1):(1000) ) );
          
          return Smooth.Constant( rank_S, constants );
          
        else
          
          l = Smooth.AffineTransformation( rank_S, rank_T );
          
          constants = List( (1):(( rank_S + 1 ) * rank_T), i -> 0.001 * Random( (1):(1000) ) );
          
          l1 = [ Smooth.Constant( 0, constants ) ];
          
          l2 = List( (1):(rank_S), i -> Smooth.Power( Random( (1):(n) ) ) );
          
          return PreCompose( Smooth, DirectProductFunctorial( Smooth, @Concatenation( l1, l2 ) ), l );
          
        end;
        
    end );
    
    Finalize( Smooth );
    
    return Smooth;
    
end );

##
@BindGlobal( "SkeletalSmoothMaps", SkeletalCategoryOfSmoothMaps( ) );

##
@InstallMethod( Eval,
          [ IsMorphismInSkeletalCategoryOfSmoothMaps, IsDenseList ],
  
  function ( f, x )
    local y;
    
    @Assert( 0, RankOfObject( Source( f ) ) == Length( x ) );
    
    y = Map( f )( x );
    
    @Assert( 0, IsDenseList( y ) );
    
    return y;
    
end );

##
@InstallMethod( CallFuncList,
          [ IsMorphismInSkeletalCategoryOfSmoothMaps, IsDenseList ],
  
  function ( f, L )
    
    return Eval( f, L[1] );
    
end );

# in GAP, f( x ) calls CallFuncList; Julia needs a callable method
( f::IsMorphismInSkeletalCategoryOfSmoothMaps.abstract_type )( x )=CallFuncList( f, [ x ] )

##
@InstallMethod( Eval,
        [ IsMorphismInSkeletalCategoryOfSmoothMaps ],
  
  f -> Eval( f, DummyInput( f ) )
);

##
@InstallMethod( EvalJacobianMatrix,
          [ IsMorphismInSkeletalCategoryOfSmoothMaps, IsDenseList ],
  
  function ( f, x )
    
    @Assert( 0, RankOfObject( Source( f ) ) == Length( x ) );
    
    return JacobianMatrix( f )( x );
    
end );

##
@InstallMethod( EvalJacobianMatrix,
        [ IsMorphismInSkeletalCategoryOfSmoothMaps ],
  
  f -> EvalJacobianMatrix( f, DummyInput( f ) )
);

##
@InstallMethod( SmoothMap,
          "datum is a list of constants, functions, strings in variables x1, x2, ..., or as in MorphismConstructor",
          [ IsSkeletalCategoryOfSmoothMaps, IsObjectInSkeletalCategoryOfSmoothMaps, IsDenseList, IsObjectInSkeletalCategoryOfSmoothMaps ],
  
  function ( Smooth, S, datum, T )
    local rank_S, rank_T, map, jacobian_matrix;
    
    # a single method because Julia cannot dispatch on the list entries
    if (ForAll( datum, c -> IsFloat( c ) || IsRat( c ) || IsExpression( c ) ))
        
        rank_S = RankOfObject( S );
        rank_T = RankOfObject( T );
        
        map = x -> datum;
        
        jacobian_matrix = x -> ListWithIdenticalEntries( rank_T, ListWithIdenticalEntries( rank_S, 0 ) );
        
        return MorphismConstructor( Smooth, S, PairGAP( map, jacobian_matrix ), T );
        
    end;
    
    if (ForAll( datum, IsFunction ))
        
        return SmoothMap( Smooth, S, datum, T, false );
        
    end;
    
    if (ForAll( datum, IsString ))
        
        @Assert( 0, Length( datum ) == RankOfObject( T ) );
        
        return SmoothMap( Smooth, S, datum, T, false );
        
    end;
    
    return MorphismConstructor( Smooth, S, datum, T );
    
end );

##
@InstallMethod( SmoothMap,
          "datum is a list of strings in variables x1, x2, ...; and a boolean use_python",
          [ IsSkeletalCategoryOfSmoothMaps, IsObjectInSkeletalCategoryOfSmoothMaps, IsDenseList, IsObjectInSkeletalCategoryOfSmoothMaps, IsBool ],
  
  function ( Smooth, S, maps, T, use_python )
    local rank_S, rank_T, vars, jacobian_matrix, map;
    
    if (@not ForAll( maps, IsString ))
        TryNextMethod( );
    end;
    
    rank_S = RankOfObject( S );
    rank_T = RankOfObject( T );
    
    @Assert( 0, Length( maps ) == rank_T );
    
    vars = DummyInputStrings( "x", rank_S );
    
    if (use_python)
      
      jacobian_matrix = JacobianMatrix( vars, maps, (1):(rank_S) );
    
    else
      
      jacobian_matrix = LazyJacobianMatrix( vars, maps, (1):(rank_S) );
      
    end;
    
    map = AsFunction( vars, @Concatenation( "[", JoinStringsWithSeparator( maps, ", " ), "]" ) );
    
    return MorphismConstructor( Smooth, S, PairGAP( map, jacobian_matrix ), T );
    
end );

##
@InstallMethod( SmoothMap,
          "datum is a function and a boolean use_python",
          [ IsSkeletalCategoryOfSmoothMaps, IsObjectInSkeletalCategoryOfSmoothMaps, IsFunction, IsObjectInSkeletalCategoryOfSmoothMaps, IsBool ],
  
  function ( Smooth, S, map, T, use_python )
    local rank_S, rank_T, vars, jacobian_matrix;
    
    rank_S = RankOfObject( S );
    rank_T = RankOfObject( T );
    
    vars = DummyInputStrings( "x", rank_S );
    
    # Remark: The map takes a row-vector and returns a row-vector, e.g., map = vec -> [ vec[1]^2 + vec[2], Sin( vec[1] ) ]
    # 
    if (use_python)
      
      jacobian_matrix = JacobianMatrix( vars, map, (1):(rank_S) );
      
    else
      
      jacobian_matrix = LazyJacobianMatrix( vars, map, (1):(rank_S) );
      
    end;
    
    return MorphismConstructor( Smooth, S, PairGAP( map, jacobian_matrix ), T );
    
end );

##
@InstallMethod( SmoothMap,
          "datum is a function",
          [ IsSkeletalCategoryOfSmoothMaps, IsObjectInSkeletalCategoryOfSmoothMaps, IsFunction, IsObjectInSkeletalCategoryOfSmoothMaps ],
  
  function ( Smooth, S, map, T )
    
    return SmoothMap( Smooth, S, map, T, true );
    
end );

##
@InstallMethod( /,
          [ IsString, IsSkeletalCategoryOfSmoothMaps ],
  
  function ( f, Smooth )
    local l1, l2;
    
    if (IntGAP( f ) != fail)
        
        return ObjectConstructor( Smooth, IntGAP( f ) );
        
    end;
    
    if (f == "Sqrt")
        
        return MorphismConstructor( Smooth, Smooth[1], [ x -> [ Sqrt( x[1] ) ], x -> [ [ 1 / (2 * Sqrt( x[1] )) ] ] ], Smooth[1] );
        
    elseif (f == "Exp")
        
        return MorphismConstructor( Smooth, Smooth[1], [ x -> [ Exp( x[1] ) ], x -> [ [ Exp( x[1] ) ] ] ], Smooth[1] );
        
    elseif (f == "Log")
        
        return MorphismConstructor( Smooth, Smooth[1], [ x -> [ Log( x[1] ) ], x -> [ [ 1 /  x[1] ] ] ], Smooth[1] );
        
    elseif (f == "Sin")
        
        return MorphismConstructor( Smooth, Smooth[1], [ x -> [ Sin( x[1] ) ], x -> [ [ Cos( x[1] ) ] ] ], Smooth[1] );
        
    elseif (f == "Cos")
        
        return MorphismConstructor( Smooth, Smooth[1], [ x -> [ Cos( x[1] ) ], x -> [ [ -Sin( x[1] ) ] ] ], Smooth[1] );
        
    elseif (f == "Constant")
        
        return function ( arg... )
            local rank_S, l;
            
            if (Length( arg ) == 2)
                rank_S = arg[1];
                l = arg[2];
            else
                rank_S = 0;
                l = arg[1];
            end;
            
            @Assert( 0, IsDenseList( l ) );
            
            return SmoothMap( Smooth, Smooth[rank_S], l, ObjectConstructor( Smooth, Length( l ) ) );
            
          end;
         
    elseif (f == "Zero")
        
        return function ( s, t )
            
            return ZeroMorphism( Smooth, Smooth[s], Smooth[t] );
            
          end;
          
    elseif (f == "IdFunc")
        
        return function ( n )
            
            return IdentityMorphism( Smooth, Smooth[n] );
            
          end;
          
    elseif (f == "Relu")
        
        return function ( n )
            local relu;
            
            relu = MorphismConstructor( Smooth,
                          Smooth[1],
                          PairGAP( x -> [ Relu( x[1] ) ], x -> [ [ (1 + SignFloat( x[1] + 1.e-50 )) / 2 ] ] ),
                          Smooth[1] );
            
            return DirectProductFunctorial( Smooth, ListWithIdenticalEntries( n, relu ) );
            
          end;
          
    elseif (f == "Sum")
        
        return function ( n )
            local map, jacobian_matrix;
            
            map = x -> [ Sum( x ) ];
            
            jacobian_matrix = x -> [ ListWithIdenticalEntries( n, 1 ) ];
            
            return MorphismConstructor( Smooth, Smooth[n], PairGAP( map, jacobian_matrix ), Smooth[1] );
            
          end;
          
    elseif (f == "Mean")
        
        return function ( n )
            local map, jacobian_matrix;
            
            map = x -> [ Sum( x ) / n ];
            
            jacobian_matrix = x -> [ ListWithIdenticalEntries( n, 1 / n ) ];
            
            return MorphismConstructor( Smooth, Smooth[n], PairGAP( map, jacobian_matrix ), Smooth[1] );
            
          end;
         
    elseif (f == "Variance_")
        
        return function ( n )
            local f, m, squares, s;
            
            @Assert( 0, n > 0 );
            
            f = Smooth.IdFunc( n );
            
            m = UniversalMorphismIntoDirectProduct( Smooth, ListWithIdenticalEntries( n, Smooth.Mean( n ) ) );
            
            squares = DirectProductFunctorial( Smooth, ListWithIdenticalEntries( n, Smooth.Power( 2 ) ) );
            
            s = PreComposeList( Smooth, [ SubtractionForMorphisms( Smooth, f, m ), squares, Smooth.Sum( n ) ] );
            
            return MultiplyWithElementOfCommutativeSemiringForMorphisms( Smooth, 1 / n, s );
            
          end;
        
    elseif (f == "Variance")
        
        return function ( n )
            local map, jacobian_matrix;
            
            @Assert( 0, n > 0 );
            
            map =
              function ( x )
                local mu;
                
                mu = Sum( x ) / n;
                
                return [ Sum( (1):(n), i -> ( x[i] - mu ) ^ 2 ) / n ];
                
              end;
            
            jacobian_matrix =
              function ( x )
                local mu;
                
                mu = Sum( x ) / n;
                
                return [ List( (1):(n), i -> 2 * ( x[i] - mu ) / n ) ];
                
              end;
            
            return MorphismConstructor( Smooth, Smooth[n], PairGAP( map, jacobian_matrix ), Smooth[1] );
            
          end;
          
    elseif (f == "StandardDeviation_")
        
        return function ( n )
            
            return PreCompose( Smooth, Smooth.Variance_( n ), Smooth.Sqrt );
            
          end;
          
    elseif (f == "StandardDeviation")
        
        return function ( n )
            local map, jacobian_matrix;
            
            @Assert( 0, n > 0 );
            
            map =
              function ( x )
                local mu;
                
                mu = Sum( x ) / n;
                
                return [ Sqrt( Sum( (1):(n), i -> ( x[i] - mu ) ^ 2 ) / n ) ];
                
              end;
            
            jacobian_matrix =
              function ( x )
                local mu, sigma;
                
                mu = Sum( x ) / n;
                
                sigma = Sqrt( Sum( (1):(n), i -> ( x[i] - mu ) ^ 2 ) / n );
                
                return [ List( (1):(n), i -> ( x[i] - mu ) / ( n * sigma ) ) ];
                
              end;
            
            return MorphismConstructor( Smooth, Smooth[n], PairGAP( map, jacobian_matrix ), Smooth[1] );
            
          end;
          
    elseif (f == "Mul")
        
        return function ( n )
            local map, jacobian_matrix;
            
            map = x -> [ Product( x ) ];
            
            jacobian_matrix = x -> [ List( (1):(n), i -> Product( @Concatenation( (1):(i - 1), (i + 1):(n) ), j -> x[j] ) ) ];
            
            return MorphismConstructor( Smooth, Smooth[n], PairGAP( map, jacobian_matrix ), Smooth[1] );
            
          end;
          
    elseif (f == "Power")
        
        return function ( n )
            local map, jacobian_matrix;
            
            map = x -> [ x[1] ^ n ];
            
            jacobian_matrix = x -> [ [ n * x[1] ^ ( n - 1 ) ] ];
            
            return MorphismConstructor( Smooth, Smooth[1], PairGAP( map, jacobian_matrix ), Smooth[1] );
            
          end;
          
    elseif (f == "PowerBase")
        
        return function ( n )
            local map, jacobian_matrix;
            
            map = x -> [ n ^ x[1] ];
            
            jacobian_matrix = x -> [ [ Log( n ) * ( n ^ x[1] ) ] ];
            
            return MorphismConstructor( Smooth, Smooth[1], PairGAP( map, jacobian_matrix ), Smooth[1] );
            
          end;
          
    # categorical construction
    elseif (f == "Sigmoid_")
        
        return function ( n )
            local h;
            
            h = PreCompose( Smooth,
                    AdditionForMorphisms( Smooth,
                        Smooth.Constant( 1, [ 1 ] ),
                        PreCompose( Smooth, AdditiveInverseForMorphisms( Smooth, Smooth.IdFunc( 1 ) ), Smooth.Exp ) ),
                    Smooth.Power( -1 ) );
            
            return DirectProductFunctorial( Smooth, ListWithIdenticalEntries( n, h ) );
            
          end;
          
    # direct construction
    elseif (f == "Sigmoid")
        
        return function ( n )
            local map, jacobian_matrix;
            
            map = x -> List( (1):(n), i -> 1 / ( 1 + Exp( -x[i] ) ) );
            
            jacobian_matrix =
              function ( x )
                
                return DiagonalMat( List( List( (1):(n), i -> Exp( -x[i] ) ), exp -> exp / ( 1 + exp ) ^ 2 ) );
                
              end;
              
            return MorphismConstructor( Smooth, Smooth[n], PairGAP( map, jacobian_matrix ), Smooth[n] );
            
          end;
          
    # categorical construction
    elseif (f == "Softmax_")
        
        return function ( n )
            local p, q;
            
            # compute Exp on all entries
            p = DirectProductFunctorial( Smooth, ListWithIdenticalEntries( n, Smooth.Exp ) );
            
            # divide by the sum
            q = PreComposeList( Smooth, [ p, Smooth.Sum( n ), Smooth.Power( -1 ) ] );
            
            # make n copies
            q = UniversalMorphismIntoDirectProduct( Smooth, ListWithIdenticalEntries( n, q ) );
            
            # compute the softmax
            return MultiplicationForMorphisms( Smooth, p, q );
            
          end;
          
    # direct construction
    elseif (f == "Softmax")
        
        return function ( n )
            local map, jacobian_matrix;
            
            map =
              function ( x )
                local max, exp_x, s;
                
                # standard trick to avoid numerical overflow
                if (GradientBasedLearningForCAP.MOD == "train")
                  
                  max = Maximum( x );
                  
                  x = List( (1):(n), i -> x[i] - max );
                  
                end;
                # trick ends here
                
                exp_x = List( (1):(n), i -> Exp( x[i] ) );
                
                s = Sum( exp_x );
                
                return List( (1):(n), i ->  exp_x[i] / s );
                
              end;
            
            jacobian_matrix =
              function ( x )
                local max, exp_x, s, d;
                
                # standard trick to avoid numerical overflow
                if (GradientBasedLearningForCAP.MOD == "train")
                  
                  max = Maximum( x );
                  
                  x = List( (1):(n), i -> x[i] - max );
                  
                end;
                # trick ends here
                
                exp_x = List( (1):(n), i -> Exp( x[i] ) );
                
                s = Sum( exp_x );
                
                d = List( (1):(n), i -> exp_x[i] / s ^ 2 );
                
                return List( (1):(n),
                    i -> List( (1):(n),
                      function ( j )
                        
                        if (i == j)
                            return  ( s - exp_x[j] ) * d[i];
                        else
                            return    ( - exp_x[j] ) * d[i];
                        end;
                        
                      end ) );
                
              end;
            
            return MorphismConstructor( Smooth, Smooth[n], PairGAP( map, jacobian_matrix ), Smooth[n] );
            
          end;
          
    # categorical construction
    elseif (f == "QuadraticLoss_")
        
        return function ( n )
            local p1, p2, diff, square, sum, total_sum;
            
            # predicted values
            p1 = ProjectionInFactorOfDirectProduct( Smooth, [ Smooth[n], Smooth[n] ], 1 );
            
            # ground truth values
            p2 = ProjectionInFactorOfDirectProduct( Smooth, [ Smooth[n], Smooth[n] ], 2 );
            
            # compute the difference
            diff = SubtractionForMorphisms( Smooth, p1, p2 );
            
            # square entries
            square = DirectProductFunctorial( Smooth, ListWithIdenticalEntries( n, Smooth.Power( 2 ) ) );
            
            # take sum
            sum = Smooth.Sum( n );
            
            # compute the total sum of squars of differences
            total_sum = PreComposeList( Smooth, [ diff, square, sum ] );
            
            # return the average
            return MultiplyWithElementOfCommutativeSemiringForMorphisms( Smooth, 1 / n, total_sum );
            
          end;
          
    # direct construction
    elseif (f == "QuadraticLoss")
        
        return function ( n )
            local map, jacobian_matrix;
            
            map = x -> [ Sum( (1):(n), i -> ( x[i] - x[n + i] ) ^ 2 ) / n ];
            
            jacobian_matrix =
              x -> [ @Concatenation(
                        List( (1):(n), i -> 2 * ( x[i] - x[n + i] ) / n ),
                        List( (1):(n), i -> 2 * ( x[n + i] - x[i] ) / n ) ) ];
            
            return MorphismConstructor( Smooth, Smooth[2 * n], PairGAP( map, jacobian_matrix ), Smooth[1] );
            
          end;
          
    # categorical construction
    elseif (f == "BinaryCrossEntropyLoss_")
        
        return function ( arg... )
            local l1, l2;
            
            if (Length( arg ) >= 1 && arg[1] != 1)
                Error( "the passed argument 'n' must be equal to 1!\n" );
            end;
            
            l1 = PreCompose( Smooth, DirectProductFunctorial( Smooth, [ Smooth.Log, Smooth.IdFunc( 1 ) ] ), Smooth.Mul( 2 ) );
            l2 = PreCompose( Smooth, SubtractionForMorphisms( Smooth, Smooth.Constant( 2, [ 1, 1 ] ), Smooth.IdFunc( 2 ) ), l1 );
            
            return AdditiveInverseForMorphisms( Smooth,
                  PreCompose( Smooth,
                      UniversalMorphismIntoDirectProduct( Smooth, [ l1, l2  ] ),
                      Smooth.Sum( 2 ) ) );
            
          end;
          
    # direct construction
    elseif (f == "BinaryCrossEntropyLoss")
        
        return function ( arg... )
            
            if (Length( arg ) >= 1 && arg[1] != 1)
                Error( "the passed argument 'n' must be equal to 1!\n" );
            end;
            
            return MorphismConstructor( Smooth,
                      Smooth[2],
                      PairGAP( x -> [ -( x[2] * Log( x[1] ) + ( 1 - x[2] ) * Log( 1 - x[1] ) ) ],
                            x -> [ [ ( 1 - x[2] ) / ( 1 - x[1] ) - x[2] / x[1], -Log( x[1] ) + Log( 1 - x[1] ) ] ] ),
                      Smooth[1] );
            
          end;
          
    # categorical construction
    elseif (f == "SigmoidBinaryCrossEntropyLoss_")
        
        return function ( arg... )
            
            if (Length( arg ) >= 1 && arg[1] != 1)
                Error( "the passed argument 'n' must be equal to 1!\n" );
            end;
            
            return PreCompose( Smooth,
                      DirectProductFunctorial( Smooth, [ Smooth.Sigmoid_( 1 ), Smooth.IdFunc( 1 ) ] ),
                      Smooth.BinaryCrossEntropyLoss_() );
            
          end;
          
    # direct construction
    elseif (f == "SigmoidBinaryCrossEntropyLoss")
        
        return function ( arg... )
            
            if (Length( arg ) >= 1 && arg[1] != 1)
                Error( "the passed argument 'n' must be equal to 1!\n" );
            end;
            
            return MorphismConstructor( Smooth,
                      Smooth[2],
                      PairGAP( x -> [ Log( 1 + Exp( -x[1] ) ) + ( 1 - x[2] ) * x[1] ],
                            x -> [ [ - x[2] + 1 - Exp( -x[1] ) / ( 1 + Exp( - x[1] ) ), - x[1] ] ] ),
                      Smooth[1] );
            
          end;
          
    # categorical construction
    elseif (f == "CrossEntropyLoss_")
        
        return function ( n )
            local p1, p2, log, log_p1, mul, total_sum;
            
            # predicted values
            p1 = ProjectionInFactorOfDirectProduct( Smooth, [ Smooth[n], Smooth[n] ], 1 );
            
            # ground truth values
            p2 = ProjectionInFactorOfDirectProduct( Smooth, [ Smooth[n], Smooth[n] ], 2 );
            
            # compute Log (n copies)
            log = DirectProductFunctorial( Smooth, ListWithIdenticalEntries( n, Smooth.Log ) );
            
            # apply log on the predicted values
            log_p1 = PreCompose( Smooth, p1, log );
            
            # multiply log_p1 with p2
            mul = MultiplicationForMorphisms( Smooth, log_p1, p2 );
            
            # compute the sum
            total_sum = PreCompose( Smooth, mul, Smooth.Sum( n ) );
            
            # return the average
            return MultiplyWithElementOfCommutativeSemiringForMorphisms( Smooth, -1 / n, total_sum );
            
          end;
          
    # direct construction
    elseif (f == "CrossEntropyLoss")
        
        return function ( n )
            local map, jacobian_matrix;
            
            map = x -> [ -Sum( (1):(n), i -> Log( x[i] ) * x[n + i] ) / n ];
            
            jacobian_matrix =
              x -> [ @Concatenation(
                        List( (1):(n), i -> -x[n + i] / ( n * x[i] ) ),
                        List( (1):(n), i -> -Log( x[i] ) / n ) ) ];
            
            return MorphismConstructor( Smooth, Smooth[2 * n], PairGAP( map, jacobian_matrix ), Smooth[1] );
            
          end;
          
    # categorical construction
    elseif (f == "SoftmaxCrossEntropyLoss_")
        
        return function ( n )
            local p1, softmax_p1, p2, p;
            
            # predicted values
            p1 = ProjectionInFactorOfDirectProduct( Smooth, [ Smooth[n], Smooth[n] ], 1 );
            
            # convert these values to probabilities
            softmax_p1 = PreCompose( Smooth, p1, Smooth.Softmax_( n ) );
            
            # ground truth values
            p2 = ProjectionInFactorOfDirectProduct( Smooth, [ Smooth[n], Smooth[n] ], 2 );
            
            # combine values again
            p = UniversalMorphismIntoDirectProduct( Smooth, [ softmax_p1, p2 ] );
            
            # compose with the cross entropy loss
            return PreCompose( Smooth, p, Smooth.CrossEntropyLoss_( n ) );
            
          end;
          
    elseif (f == "SoftmaxCrossEntropyLoss")
        
        return function ( n )
            local map, jacobian_matrix;
            
            map =
              function ( x )
                local max, l;
                
                # standard trick to avoid numerical overflow
                if (GradientBasedLearningForCAP.MOD == "train")
                  
                  max = Maximum( List( (1):(n), i -> x[i] ) );
                  
                  x = @Concatenation( List( (1):(n), i -> x[i] - max ), List( (1):(n), i -> x[n + i] ) );
                  
                end;
                # end of the trick
                
                l = Log( Sum( (1):(n), i -> Exp( x[i] ) ) );
                
                return [ Sum( (1):(n), i -> ( l - x[i] ) * x[n + i] ) / n ];
                
              end;
            
            jacobian_matrix =
              function ( x )
                local max, exp_x, s, l, c;
                
                # standard trick to avoid numerical overflow
                if (GradientBasedLearningForCAP.MOD == "train")
                  
                  max = Maximum( List( (1):(n), i -> x[i] ) );
                  
                  x = @Concatenation( List( (1):(n), i -> x[i] - max ), List( (1):(n), i -> x[n + i] ) );
                  
                end;
                # end of the trick
                
                exp_x = List( (1):(n), i -> Exp( x[i] ) );
                
                s = Sum( exp_x );
                
                l = Log( s );
                
                c = Sum( (1):(n), i -> x[n + i] ) / s;
                
                return [ @Concatenation(
                        List( (1):(n), i -> ( c * exp_x[i] - x[n + i] ) / n ),
                        List( (1):(n), i -> ( l - x[i] ) / n ) ) ];
                
              end;
              
            return MorphismConstructor( Smooth, Smooth[2 * n], PairGAP( map, jacobian_matrix ), Smooth[1] );
            
          end;
          
    # categorical construction
    elseif (f == "AffineTransformation_")
        
        return function ( m, n )
            local S, T, diagram, weights, vec, components;
            
            # the input vector consists of (m + 1) * n + m entries from which (m + 1) * n are parameters
            S = ObjectConstructor( Smooth, ( m + 1 ) * n + m );
            
            # the output vector consists of n entries
            T = Smooth[n];
            
            diagram = @Concatenation( ListWithIdenticalEntries( n, Smooth[m + 1] ), [ Smooth[m] ] );
            
            # the columns of the weight matrix
            weights = List( (1):(n), i -> ProjectionInFactorOfDirectProductWithGivenDirectProduct( Smooth, diagram, i, S ) );
            
            # the input vector
            vec = ProjectionInFactorOfDirectProductWithGivenDirectProduct( diagram, n + 1, S );
            
            # append 1 to the end of the input vector
            vec = DirectProductFunctorial( Smooth, [ vec, Smooth.Constant( 0, [ 1 ] ) ] );
            
            # compute the dot products
            components = List( (1):(n), i -> PreCompose( Smooth, MultiplicationForMorphisms( Smooth, vec, weights[i] ), Smooth.Sum( m + 1 ) ) );
            
            # i.e., the output vector is the linear combination of the rows of the weight matrix using the coeffs: [vec 1]
            return UniversalMorphismIntoDirectProductWithGivenDirectProduct( Smooth,
                          ListWithIdenticalEntries( n, Smooth[1] ), S, components, T );
            
          end;
          
    elseif (f == "AffineTransformation")
        
        return function ( m, n )
            local map, jacobian_matrix;
            
            map =
              x -> List( (1):(n), i -> Sum( (1):(m), j ->  x[( i - 1 ) * ( m + 1 ) + j] * x[( m + 1 ) * n + j] ) + x[i * ( m + 1 )] );
            
            jacobian_matrix =
              x ->  List( (1):(n), i ->
                      @Concatenation(
                        ListWithIdenticalEntries( ( i - 1 ) * ( m + 1 ), 0 ),
                        List( (( m + 1 ) * n + 1):(( m + 1 ) * n + m), i -> x[i] ),
                        [ 1 ],
                        ListWithIdenticalEntries( ( n - i ) * ( m + 1 ), 0 ),
                        List( (( i - 1 ) * ( m + 1 ) + 1):(( i - 1 ) * ( m + 1 ) + m), i -> x[i] ) ) );
            
            return MorphismConstructor( Smooth, ObjectConstructor( Smooth, m * ( n + 1 ) + n ), PairGAP( map, jacobian_matrix ), Smooth[n] );
            
          end;
         
    elseif (f == "AffineTransformationWithDropout")
         
        return function( m, n, percentage )
            local map, jacobian_matrix, dropout;
            
            map =
              function ( x )
                local i;
                
                if (GradientBasedLearningForCAP.MOD == "basic")
                  
                  # dropout is activated only while training
                  return ListWithIdenticalEntries( n, 1 );
                  
                elseif (GradientBasedLearningForCAP.MOD == "train")
                  
                  i = IntGAP( percentage * n );
                  
                  return Shuffle( @Concatenation( ListWithIdenticalEntries( i, 0 ), ListWithIdenticalEntries( n - i, 1 ) ) );
                  
                end;
                  
              end;
              
              jacobian_matrix = x -> ListWithIdenticalEntries( n, ListWithIdenticalEntries( m + ( m + 1 ) * n, 0 ) );
              
              dropout = MorphismConstructor( Smooth, ObjectConstructor( Smooth, m + ( m + 1 ) * n ), PairGAP( map, jacobian_matrix ), Smooth[n] );
              
              return MultiplicationForMorphisms( Smooth, dropout, Smooth.AffineTransformation( m, n ) );
            
          end;
          
    elseif (f == "PolynomialTransformation")
      
        return function ( m, n, degree )
            local combs, powers, non_trivial_powers, p, nr_parameters, map, diff_powers, non_trivial_powers_, jacobian_matrix;
            
            combs = List( Combinations( (1):(degree + m), m ), comb -> @Concatenation( [ 0 ], comb, [degree + m + 1] ) );
            
            powers = List( combs, comb -> List( (1):(m), i -> comb[i+1] - comb[i] - 1 ) );
            
            non_trivial_powers = List( powers, power -> PositionsProperty( power, e -> e != 0 ) );
            
            p = Length( powers );
            
            nr_parameters = p * n;
            
            diff_powers =
                List( (1):(m), i ->
                  List( (1):(p), j ->
                    [ powers[j][i], List( (1):(m), k -> powers[j][k] - KroneckerDelta( i, k ) ) ] ) );
            
            non_trivial_powers_ =
                List( (1):(m), i ->
                  List( (1):(p), j ->
                    PositionsProperty( diff_powers[i][j][2], e -> e > 0 ) ) );
            
            map =
              function ( vec )
                local w, x, x_powers;
                
                w = List( (1):(nr_parameters), i -> vec[i] );
                
                w = SplitDenseList( w, p );
                
                x = List( (nr_parameters + 1):(nr_parameters + m), i -> vec[i] );
                
                x_powers = List( (1):(p), i -> Product( non_trivial_powers[p - i + 1], j -> x[j] ^ powers[p - i + 1][j] ) );
                
                return List( (1):(n), i -> Sum( (1):(p), j -> w[i][j] * x_powers[j] ) );
                
              end;
            
            jacobian_matrix =
              function ( vec )
                local w, x, x_powers, zeros, J_w, J_x;
                
                w = List( (1):(nr_parameters), i -> vec[i] );
                
                w = SplitDenseList( w, p );
                
                x = List( (nr_parameters + 1):(nr_parameters + m), i -> vec[i] );
                
                x_powers = List( (1):(p), i -> Product( non_trivial_powers[p - i + 1], j -> x[j] ^ powers[p - i + 1][j] ) );
                
                zeros = ListWithIdenticalEntries( p, 0 );
                
                J_w =
                  List( (1):(n), i ->
                    @Concatenation(
                      @Concatenation( ListWithIdenticalEntries( i - 1, zeros ) ),
                      x_powers,
                      @Concatenation( ListWithIdenticalEntries( n - i, zeros ) ) ) );
                
                x_powers =
                  List( (1):(m),
                    i -> List( (1):(p),
                      j -> diff_powers[i][p - j + 1][1] * Product( non_trivial_powers_[i][p - j + 1], k -> x[k] ^ diff_powers[i][p - j + 1][2][k] ) ) );
               
                J_x = List( (1):(n), i -> List( (1):(m), j -> w[i] * x_powers[j] ) );
                
                return ListN( J_w, J_x, Concatenation );
                
              end;
            
            return MorphismConstructor( Smooth, Smooth[nr_parameters + m], PairGAP( map, jacobian_matrix ), Smooth[n] );
            
          end;
          
    else
        
        Error( "unrecognized-string!\n" );
        
    end;
    
end );

#= comment for Julia
INSTALL_DOT_METHOD( IsSkeletalCategoryOfSmoothMaps );
# =#

## e.g., DummyInputStringsForAffineTransformation( 2, 4, "w", "b" [, "x"] )
##
@InstallGlobalFunction( DummyInputStringsForAffineTransformation,
  
  function ( arg... )
    local m, n, weight_str, bias_str, input_str, input_length, parameters;
    
    m = arg[1];
    n = arg[2];
    
    weight_str = arg[3];
    bias_str = arg[4];
    
    if (Length( arg ) > 4)
        input_str = arg[5];
        input_length = m;
    else
        input_length = 0;
    end;
    
    parameters =
          @Concatenation(
            TransposedMat(
              @Concatenation(
                  List( (1):(m), i -> List( (1):(n), j -> @Concatenation( weight_str, StringGAP( i ), "_", StringGAP( j ) ) ) ),
                  [ List( (1):(n), j -> @Concatenation( bias_str, "_", StringGAP( j ) ) ) ] ) ) );
    
    return @Concatenation( parameters, List( (1):(input_length), i -> @Concatenation( input_str, StringGAP( i ) ) ) );

end );

##
@InstallGlobalFunction( AvailableSkeletalSmoothMaps,
  
  function ( arg... )
    
    return [
      "Sqrt",
      "Exp",
      "Log",
      "Sin",
      "Cos",
      "Constant",
      "Zero",
      "IdFunc",
      "Relu",
      "Sum",
      "Mean",
      "Variance",
      "StandardDeviation",
      "Mul",
      "Power",
      "PowerBase",
      "Sigmoid",
      "Softmax",
      "QuadraticLoss",
      "BinaryCrossEntropyLoss",
      "SigmoidBinaryCrossEntropyLoss",
      "CrossEntropyLoss",
      "SoftmaxCrossEntropyLoss",
      "AffineTransformation",
    ];
    
end );

##
@InstallGlobalFunction( DummyInputForAffineTransformation,
  
  function ( arg... )
    
    return CreateContextualVariables( CallFuncList( DummyInputStringsForAffineTransformation, arg ) );
    
end );

## e.g., DummyInputStringsForAffineTransformation( 2, 4, degree, "w", "b" [, "x"] )
##
@InstallGlobalFunction( DummyInputStringsForPolynomialTransformation,
  
  function ( arg... )
    local m, n, degree, weight_str, bias_str, input_str, input_length, combs, powers, p, nr_parameters, parameters;
    
    m = arg[1];
    n = arg[2];
    degree = arg[3];
    
    weight_str = arg[4];
    
    if (Length( arg ) > 4)
        input_str = arg[5];
        input_length = m;
    else
        input_length = 0;
    end;
    
    combs = List( Combinations( (1):(degree + m), m ), comb -> @Concatenation( [ 0 ], comb, [degree + m + 1] ) );
    
    powers = List( combs, comb -> List( (1):(m), i -> comb[i + 1] - comb[i] - 1 ) );
    
    p = Length( powers );
    
    nr_parameters = p * n;
    
    parameters =
      @Concatenation(
        TransposedMat(
            List( (1):(p),
              i -> List( (1):(n),
                j -> @Concatenation( weight_str, StringGAP( j ), "__", JoinStringsWithSeparator( powers[p - i + 1], "_" ) ) ) ) ) );
    
    return @Concatenation( parameters, List( (1):(input_length), i -> @Concatenation( input_str, StringGAP( i ) ) ) );

end );

##
@InstallGlobalFunction( DummyInputForPolynomialTransformation,
  
  function ( arg... )
    
    return CreateContextualVariables( CallFuncList( DummyInputStringsForPolynomialTransformation, arg ) );
    
end );

##
@InstallMethod( ^,
        [ IsMorphismInSkeletalCategoryOfSmoothMaps, IsAdditiveElement ],
  
  function ( f, n )
    local Smooth, p;
    
    Smooth = CapCategory( f );
    
    p = DirectProductFunctorial( Smooth, ListWithIdenticalEntries( RankOfObject( Target( f ) ), Smooth.Power( n ) ) );
    
    return PreCompose( Smooth, f, p );
    
end );

##
@InstallMethod( *,
        [ IsMorphismInSkeletalCategoryOfSmoothMaps, IsMorphismInSkeletalCategoryOfSmoothMaps ],
  
  function ( f, g )
    
    return MultiplicationForMorphisms( f, g );
    
end );

##
@InstallMethod( /,
        [ IsMorphismInSkeletalCategoryOfSmoothMaps, IsMorphismInSkeletalCategoryOfSmoothMaps ],
  
  function ( f, g )
    
    return MultiplicationForMorphisms( f, g ^ -1 );
    
end );


##
@InstallMethod( LaTeXOutput,
        [ IsObjectInSkeletalCategoryOfSmoothMaps ],
  
  function ( U )
    
    return @Concatenation( "\\mathbb[R]^[", StringGAP( RankOfObject( U ) ), "]" );
    
end );

##
@InstallMethod( LaTeXOutput,
        [ IsMorphismInSkeletalCategoryOfSmoothMaps ],
  
  @FunctionWithNamedArguments(
    [
      [ "dummy_input", fail ],
    ],
    function ( CAP_NAMED_ARGUMENTS, f )
    local input, rank_S, rank_T, vars, all, maps, jacobian_matrix;
    
    input = dummy_input;
    
    if (input == fail)
        input = DummyInput( f );
    end;
    
    rank_S = RankOfObject( Source( f ) );
    rank_T = RankOfObject( Target( f ) );
    
    vars = List( input, StringGAP );
    
    all = LaTeXOutputUsingPython( vars, List( @Concatenation( Eval( f, input ), @Concatenation( EvalJacobianMatrix( f, input ) ) ), StringGAP ) );
    
    maps = all[(1):(rank_T)];
    
    jacobian_matrix = List( (0):(rank_T - 1), i -> all[(rank_T + i * rank_S + 1):(rank_T + ( i + 1 ) * rank_S)] );
    
    return @Concatenation(
              "\\begin[array][c]\n",
              LaTeXOutput( Source( f ) ),
              "\\rightarrow",
              LaTeXOutput( Target( f ) ),
              "\\\\ \n \\hline \\\\ \n \\left( \\begin[array][l]\n",
              JoinStringsWithSeparator( maps, " \\\\ \n " ),
              "\n\\end[array] \\right)",
              
              "\\\\ \n \\\\ \n \\hline \\\\ \n \\left( \\begin[array][",
              @Concatenation( ListWithIdenticalEntries( rank_S, "l" ) ),
              "]\n",
              JoinStringsWithSeparator( List( jacobian_matrix, l -> JoinStringsWithSeparator( l, " & " ) ), " \\\\ \n " ),
              "\n\\end[array] \\right)",
              
              "\n\\end[array]"
            );
    
end ) );

##
@InstallMethod( ViewString,
          [ IsObjectInSkeletalCategoryOfSmoothMaps ],
  
  function ( U )
    
    return @Concatenation( "ℝ^", StringGAP( RankOfObject( U ) ) );
    
end );

##
@InstallMethod( ViewString,
          [ IsMorphismInSkeletalCategoryOfSmoothMaps ],
  
  function ( f )
    
    return @Concatenation(
              ViewString( Source( f ) ),
              " -> ",
              ViewString( Target( f ) ) );
    
end );

##
@InstallMethod( DisplayString,
          [ IsMorphismInSkeletalCategoryOfSmoothMaps ],
  
  @FunctionWithNamedArguments(
    [
      [ "dummy_input", fail ],
    ],
    function ( CAP_NAMED_ARGUMENTS, f )
    local input, maps;
    
    input = dummy_input;
    
    if (input == fail)
        input = DummyInput( f );
    end;
    
    maps = List( Eval( f, input ), e -> @Concatenation( "‣ ", ViewString( e ) ) );
    
    return @Concatenation(
              ViewString( Source( f ) ),
              " -> ",
              ViewString( Target( f ) ),
              "\n\n",
              JoinStringsWithSeparator( maps, "\n" ), "\n" );
    
end ) );

# in Julia, Display is derived from DisplayString
#= comment for Julia
##
@InstallMethod( Display,
          [ IsMorphismInSkeletalCategoryOfSmoothMaps ],
  
  function ( f )
    local dummy_input, m;
    
    dummy_input = CAP_INTERNAL_RETURN_OPTION_OR_DEFAULT( "dummy_input", DummyInput( f ) );
    
    Print( ViewString( Source( f ) ), " -> ", ViewString( Target( f ) ), "\n\n" );
    
    for m in Eval( f, dummy_input )
        Display( @Concatenation( "‣ ", ViewString( m ) ) );
    end;
    
end );
# =#
