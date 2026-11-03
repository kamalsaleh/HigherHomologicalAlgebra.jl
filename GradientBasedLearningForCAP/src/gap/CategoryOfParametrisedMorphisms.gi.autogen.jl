# SPDX-License-Identifier: GPL-2.0-or-later
# GradientBasedLearningForCAP: Gradient Based Learning via Category Theory
#
# Implementations
#



##
@InstallMethod( CategoryOfParametrisedMorphisms,
          [ IsCapCategory ],
  
  function ( C )
    local name, Para;
    
    if (!(IsStrictMonoidalCategory( C ) && IsSymmetricMonoidalCategory( C )))
        Error( "the passed category must be a strict symmetric monoidal category" );
    end;
    
    name = @Concatenation( "CategoryOfParametrisedMorphisms( ", Name( C ), " )" );
    
    Para = CreateCapCategory( name,
             IsCategoryOfParametrisedMorphisms,
             IsObjectInCategoryOfParametrisedMorphisms,
             IsMorphismInCategoryOfParametrisedMorphisms,
             IsCapCategoryTwoCell
            ; overhead = false );
    
    SetUnderlyingCategory( Para, C );
    
    ## Adding Operations
    ##
    AddObjectConstructor( Para,
      
      function ( Para, U )
        
        return CreateCapCategoryObjectWithAttributes( Para,
                  UnderlyingObject, U );
        
    end );
    
    ##
    AddObjectDatum( Para,
      
      function ( Para, A )
        
        return UnderlyingObject( A );
        
    end );
    
    ##
    AddIsWellDefinedForObjects( Para,
      
      function ( Para, A )
        
        return IsWellDefinedForObjects( UnderlyingCategory( Para ), UnderlyingObject( A ) );
        
    end );
    
    ##
    AddIsEqualForObjects( Para,
      
      function ( Para, A, B )
        
        return IsEqualForObjects( UnderlyingCategory( Para ),
                  UnderlyingObject( A ),
                  UnderlyingObject( B ) );
    end );
    
    # f_P:A -> B in Para is defined by an object P (in C) and a morphism f:P⊗A -> B (in C)
    AddMorphismConstructor( Para,
      
      function ( Para, source, datum, target )
        
        return CreateCapCategoryMorphismWithAttributes( Para,
                    source, target,
                    UnderlyingObject, datum[1],
                    UnderlyingMorphism, datum[2] );

    end );
    
    ##
    AddMorphismDatum( Para,
      
      function ( Para, f )
        
        return PairGAP( UnderlyingObject( f ), UnderlyingMorphism( f ) );
        
    end );
    
    ##
    AddIsWellDefinedForMorphisms( Para,
      
      function ( Para, f )
        local C, f_o, f_m, S, T;
        
        C = UnderlyingCategory( Para );
        
        f_o = UnderlyingObject( f );
        f_m = UnderlyingMorphism( f );
        
        S = UnderlyingObject( Source( f ) );
        T = UnderlyingObject( Target( f ) );
        
        return  IsWellDefinedForObjects( C, f_o ) &&
                IsWellDefinedForMorphisms( C, f_m ) &&
                IsEqualForObjects( C, Source( f_m ), TensorProductOnObjects( C, f_o, S ) ) &&
                IsEqualForObjects( C, Target( f_m ), T );
    end );
    
    ##
    AddIsEqualForMorphisms( Para,
      
      function ( Para, f, g )
        
        C = UnderlyingCategory( Para );
        
        return  IsEqualForObjects( Para, Source( f ), Source( g ) ) &&
                IsEqualForObjects( Para, Target( f ), Target( g ) ) &&
                IsEqualForObjects( C, UnderlyingObject( f ), UnderlyingObject( g ) ) &&
                IsEqualForMorphisms( C, UnderlyingMorphism( f ), UnderlyingMorphism( g ) );
        
    end );
    
    ##
    AddIsCongruentForMorphisms( Para,
      
      function ( Para, f, g )
        
        C = UnderlyingCategory( Para );
        
        return  IsEqualForObjects( Para, Source( f ), Source( g ) ) &&
                IsEqualForObjects( Para, Target( f ), Target( g ) ) &&
                IsEqualForObjects( C, UnderlyingObject( f ), UnderlyingObject( g ) ) &&
                IsCongruentForMorphisms( C, UnderlyingMorphism( f ), UnderlyingMorphism( g ) );
        
    end );
    
    AddIdentityMorphism( Para,
      
      function ( Para, A )
        
        C = UnderlyingCategory( Para );
        
        return MorphismConstructor( Para,
                  A,
                  PairGAP( TensorUnit( C ), IdentityMorphism( C, UnderlyingObject( A ) ) ),
                  A );
        
    end );
    
    #
    #      P        Q
    #  S -----> U -----> T
    #      f        g
    #
    #          QxP
    #  S --------------> T
    #
    AddPreCompose( Para,
      
      function ( Para, f, g )
        local C, f_o, f_m, g_o, g_m;
        
        C = UnderlyingCategory( Para );
        
        f_o = UnderlyingObject( f );
        g_o = UnderlyingObject( g );
        
        f_m = UnderlyingMorphism( f );
        g_m = UnderlyingMorphism( g );
        
        return MorphismConstructor( Para,
                  Source( f ),
                  PairGAP( TensorProductOnObjects( C, g_o, f_o ), PreCompose( C, TensorProductOnMorphisms( C, IdentityMorphism( C, g_o ), f_m ), g_m ) ),
                  Target( g ) );
        
    end );
    
    ##
    AddSimplifyMorphism( Para,
      
      function ( Para, f, n )
        local C;
        
        C = UnderlyingCategory( Para );
        
        return MorphismConstructor( Para,
                  Source( f ),
                  PairGAP( UnderlyingObject( f ), SimplifyMorphism( C, UnderlyingMorphism( f ), n ) ),
                  Target( f ) );
        
    end );
    
    Finalize( Para );
    
    return Para;
    
end );

##
@InstallMethod( /,
          [ IsCapCategoryMorphism, IsCategoryOfParametrisedMorphisms ],
  
  function ( f, Para )
    local C;
    
    C = CapCategory( f );
    
    @Assert( 0, IsIdenticalObj( C, UnderlyingCategory( Para ) ) );
    
    return MorphismConstructor( Para,
                ObjectConstructor( Para, Source( f ) ),
                PairGAP( TensorUnit( C ), f ),
                ObjectConstructor( Para, Target( f ) ) );
    
end );

# Input:
#
#     P
#
# S -----> T
#     f
#
# a categorical implementation:
#
#                 S               0
#
# PreCompose( P -----> PxS, PxS -----> B )
#                 b               f
#
# where b == Braiding( S, P );
#
# a direct implementation:
#
@InstallMethod( FlipParameterAndSource,
          [ IsMorphismInCategoryOfParametrisedMorphisms ],
  
  function ( f )
    local Para, C, P, S, h;
    
    Para = CapCategory( f );
    
    C = UnderlyingCategory( Para );
    
    P = UnderlyingObject( f );
    
    S = UnderlyingObject( Source( f ) );
    
    h = PreCompose( C, Braiding( C, S, P ), UnderlyingMorphism( f ) );
    
    return MorphismConstructor( Para,
              ObjectConstructor( Para, P ),
              PairGAP( S, h ),
              Target( f ) );
    
end );


# Input:
#
#     Q
#     |
#     |r
#     |
#     V
#     P
#
# S -----> T
#     f
#
# a categorical implementation:
#
#                         0                    P
#
# Switch( PreCompose( Q -----> P, Switch( S ------> T ) ) )
#                         r                    f
#
# a direct implementation:
#
@InstallMethod( ReparametriseMorphism,
          [ IsMorphismInCategoryOfParametrisedMorphisms, IsCapCategoryMorphism ],
  
  function ( f, r )
    local Para, C, S, h;
    
    Para = CapCategory( f );
    
    C = UnderlyingCategory( Para );
    
    @Assert( 0, IsIdenticalObj( C, CapCategory( r ) ) );
    
    S = UnderlyingObject( Source( f ) );
    
    h = PreCompose( C,
            TensorProductOnMorphisms( C, r, IdentityMorphism( C, S ) ),
            UnderlyingMorphism( f ) );
    
    return MorphismConstructor( Para,
              Source( f ),
              PairGAP( Source( r ), h ),
              Target( f ) );
    
end );

##
@InstallMethod( Eval,
        [ IsMorphismInCategoryOfParametrisedMorphisms, IsDenseList ],
  
  function( f, input_list )
    
    # if input_list is a pair of parameter_vector and input_vector, concatenate them
    if (Length( input_list ) == 2 && IsDenseList( input_list[1] ) && IsDenseList( input_list[2] ))
        input_list = @Concatenation( input_list[1], input_list[2] );
    end;
    
    return Eval( UnderlyingMorphism( f ), input_list );
    
end );

##
@InstallMethod( NaturalEmbedding,
        [ IsCapCategory, IsCategoryOfParametrisedMorphisms ],
  
  function ( C, Para )
    local tau;
    
    @Assert( 0, IsIdenticalObj( C, UnderlyingCategory( Para ) ) );
    
    tau = CapFunctor( "Natural embedding into category of parametrised morphisms", C, Para );
    
    AddObjectFunction( tau,
      
      function ( A )
        
        return ObjectConstructor( Para, A );
        
    end );
    
    AddMorphismFunction( tau,
      
      function ( source, f, target )
        
        return MorphismConstructor( Para, source, PairGAP( TensorUnit( C ), f ), target );
        
    end );
    
    return tau;
    
end );

##
@InstallMethod( EmbeddingIntoCategoryOfParametrisedMorphisms,
        [ IsCategoryOfParametrisedMorphisms, IsCategoryOfParametrisedMorphisms ],
  
  function ( Para, Para_Lenses )
    local C, Lenses, iota, delta;
    
    C = UnderlyingCategory( Para );
    
    Lenses = UnderlyingCategory( Para_Lenses );
    
  iota = ReverseDifferentialLensFunctor( C );
    
    delta = CapFunctor( "Embedding into category of parametrised morphisms", Para, Para_Lenses );
    
    AddObjectFunction( delta,
      
      function ( A )
        
        return ObjectConstructor( Para_Lenses, ObjectConstructor(  Lenses, ListWithIdenticalEntries( 2, UnderlyingObject( A ) ) ) );
        
    end );
    
    AddMorphismFunction( delta,
      function ( source, f, target )
        
        return MorphismConstructor( Para_Lenses,
                  source,
                  PairGAP( ObjectConstructor(  Lenses, ListWithIdenticalEntries( 2, UnderlyingObject( f ) ) ), ApplyFunctor( iota, UnderlyingMorphism( f ) ) ),
                  target );
        
    end );
    
    return delta;
    
end );

##
@InstallMethod( /,
          [ IsString, IsCategoryOfParametrisedMorphisms ],
  
  function ( f, Para )
    local C, h;
    
    C = UnderlyingCategory( Para );
    
    if (@not IsSkeletalCategoryOfSmoothMaps( C ))
        TryNextMethod( );
    end;
    
    if (IntGAP( f ) != fail)
      
      return C[f] / Para;
      
    elseif (f in [ "AffineTransformation_", "AffineTransformation", "AffineTransformationWithDropout" ])
      
      return function ( arg... )
          local m, n, h, S, T, P;
          
          m = arg[1];
          n = arg[2];
          
          h = CallFuncList( C[f], arg );
          
          S = ObjectConstructor( Para, ObjectConstructor( C, m ) );
          T = ObjectConstructor( Para, Target( h ) );
          
          P = ObjectConstructor( C, ( m + 1 ) * n );
          
          return MorphismConstructor( Para, S, PairGAP( P, h ), T );
          
        end;
        
    elseif (f == "PolynomialTransformation")
      
      return function( m, n, degree )
          local h, S, T, P;
          
          h = CallFuncList( C[f], [ m, n, degree ] );
          
          S = ObjectConstructor( Para, ObjectConstructor( C, m ) );
          T = ObjectConstructor( Para, Target( h ) );
          
          P = ObjectConstructor( C, Binomial( degree + m, m ) * n );
          
          return MorphismConstructor( Para, S, PairGAP( P, h ), T );
          
        end;
        
    elseif (f in [ "Constant", "Zero", "IdFunc", "Sum", "Mean", "Mul", "Power", "PowerBase", "Relu", "Sigmoid_", "Sigmoid", "Softmax_", "Softmax",
                "QuadraticLoss_", "QuadraticLoss", "CrossEntropyLoss_", "CrossEntropyLoss", "SoftmaxCrossEntropyLoss_", "SoftmaxCrossEntropyLoss",
                "SigmoidBinaryCrossEntropyLoss_", "SigmoidBinaryCrossEntropyLoss" ])
      
      return function ( arg... )
          
          return CallFuncList( C[f], arg ) / Para;
          
        end;
        
    elseif (f in [ "Sqrt", "Exp", "Log", "Sin", "Cos" ])
        
        return C[f] / Para;
        
    else
        
        Error( "unrecognized-string!\n" );
        
    end;
    
end );

#= comment for Julia
INSTALL_DOT_METHOD( IsCategoryOfParametrisedMorphisms );
# =#

##
@InstallMethod( Batchify,
          [ IsMorphismInCategoryOfParametrisedMorphisms, IsInt ],
  
  function ( f, n )
    local Para, C, P, A, B, diagram_S, S, diagram_T, T, F1, F2, h, u, g;
    
    Para = CapCategory( f );
    
    C = UnderlyingCategory( Para );
    
    P = UnderlyingObject( f );
    
    A = UnderlyingObject( Source( f ) );
    
    B = UnderlyingObject( Target( f ) );
    
    if (RankOfObject( B ) != 1)
        Error( "the rank of the target must be equal to 1!\n" );
    end;
    
    diagram_S = @Concatenation( [ P ], ListWithIdenticalEntries( n, A ) );
    
    S = DirectProduct( diagram_S );
    
    diagram_T = @Concatenation( ListWithIdenticalEntries( n, [ P, A ] ) );
    
    T = DirectProduct( diagram_T );
    
    F1 = @Concatenation( List( (1):(n), i -> [ 0, i ] ) );
    
    F2 = @Concatenation(
            ListWithIdenticalEntries( n,
              [ IdentityMorphism( C, P ), IdentityMorphism( C, A ) ] ) );
    
    h = MorphismBetweenDirectProductsWithGivenDirectProducts( C,
            S, diagram_S, PairGAP( F1, F2 ), diagram_T, T );
    
    u = DirectProductFunctorial( C,
            ListWithIdenticalEntries( n, UnderlyingMorphism( f ) ) );
    
    g = PreCompose( C, PreCompose( C, h, u ), C.Mean( n ) );
    
    S = ObjectConstructor( Para,
            DirectProduct( C, ListWithIdenticalEntries( n, A ) ) );
    
    T = ObjectConstructor( Para, Target( g ) );
    
    return MorphismConstructor( Para, S, PairGAP( P, g ), T );
    
end );

##
@InstallMethod( ViewString,
          [ IsObjectInCategoryOfParametrisedMorphisms ],
  
  function ( A )
    
    return ViewString( UnderlyingObject( A ) );
    
end );

##
@InstallMethod( DisplayString,
          [ IsObjectInCategoryOfParametrisedMorphisms ],
  
  function ( A )
    
    return @Concatenation( "An object in ", Name( CapCategory( A ) ), " defined by:\n\n", DisplayString( UnderlyingObject( A ) ) );
    
end );

# in Julia, Display is derived from DisplayString
#= comment for Julia
##
@InstallMethod( Display,
          [ IsObjectInCategoryOfParametrisedMorphisms ],
  
  function ( A )
    
    Print( "An object in ", Name( CapCategory( A ) ), " defined by:\n\n" );
    Display( UnderlyingObject( A ) );
    
end );
# =#

##
@InstallMethod( ViewString,
          [ IsMorphismInCategoryOfParametrisedMorphisms ],
  
  function ( f )
    
    return @Concatenation(
        ViewString( Source( f ) ),
        " -> ",
        ViewString( Target( f ) ),
        " defined by:",
        "\n\nUnderlying Object:\n-----------------\n",
        ViewString( UnderlyingObject( f ) ),
        "\n\nUnderlying Morphism:\n-------------------\n",
        ViewString( UnderlyingMorphism( f ) ) );
    
end );

##
@InstallMethod( DisplayString,
          [ IsMorphismInCategoryOfParametrisedMorphisms ],
  
  @FunctionWithNamedArguments(
    [
      [ "dummy_input", fail ],
    ],
    function ( CAP_NAMED_ARGUMENTS, f )
    
    return @Concatenation(
        ViewString( Source( f ) ),
        " -> ",
        ViewString( Target( f ) ),
        " defined by:",
        "\n\nUnderlying Object:\n-----------------\n",
        ViewString( UnderlyingObject( f ) ),
        "\n\nUnderlying Morphism:\n-------------------\n",
        DisplayString( UnderlyingMorphism( f ); dummy_input = dummy_input ) );
    
end ) );

# in Julia, Display is derived from DisplayString
#= comment for Julia
##
@InstallMethod( Display,
          [ IsMorphismInCategoryOfParametrisedMorphisms ],
  
  function ( f )
    
    Print(
      @Concatenation(
        ViewString( Source( f ) ),
        " -> ",
        ViewString( Target( f ) ),
        " defined by:",
        "\n\nUnderlying Object:\n-----------------\n",
        ViewString( UnderlyingObject( f ) ),
        "\n\nUnderlying Morphism:\n-------------------\n" ) );
    
    Display( UnderlyingMorphism( f ) );
    
end );
# =#
