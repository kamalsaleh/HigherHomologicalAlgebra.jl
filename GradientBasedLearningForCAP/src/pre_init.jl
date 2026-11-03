@DeclareFilter( "IsNearAdditiveElementWithInverse", IsAttributeStoringRep );
@DeclareFilter( "IsAdditiveElement", IsObject );
@DeclareFilter( "IsMultiplicativeElement", IsObject );
global const IsFloat = CAP.Filter( "IsFloat", Float64 );

( ::typeof( CAP.ViewString ) )( x::Float64 ) = string( x )
( ::typeof( CAP.StringGAP ) )( x::Float64 ) = string( x )

NewInfoClass( name ) = CAP.InfoClass( name, 0 )
NewFamily( name ) = CAP.NewFamily( name )
NewFamily( name, filter ) = NewFamily( name )

Unique( list ) = unique( list )

const IntegerOrRational = Union{ Integer, Rational }

AsBigRational( a ) = Rational{ BigInt }( a )
function DeclareRepresentation( name, parent_filter, fields )
	@eval global $(Symbol( name )) = $(NewFilter( name, parent_filter ))
end

function DeclareSynonym( name, value )
     symbol = Symbol( name )
     @eval global $symbol = $value
     # GAP has one global namespace; exporting makes the name visible to whoever did `using` this package
     @eval export $symbol
end

@DeclareOperation( "Sin", [ IsObject ] );
@DeclareOperation( "Cos", [ IsObject ] );
@DeclareOperation( "Tan", [ IsObject ] );
@DeclareOperation( "Cot", [ IsObject ] );
@DeclareOperation( "Tanh", [ IsObject ] );
@DeclareOperation( "Coth", [ IsObject ] );
@DeclareOperation( "Log", [ IsObject ] );
@DeclareOperation( "Exp", [ IsObject ] );
@DeclareOperation( "Sqrt", [ IsObject ] );
@DeclareOperation( "Square", [ IsObject ] );
@DeclareOperation( "AbsoluteValue", [ IsObject ] );
@DeclareOperation( "Maximum", [ IsObject ] );
@DeclareOperation( "Minimum", [ IsObject ] );
@DeclareOperation( "SignFloat", [ IsObject ] );
@DeclareOperation( "AdditiveInverseMutable", [ IsObject ] );


# numeric versions of the GAP built-ins, for plain numbers; methods for expressions are installed from the GAP sources
for ( operation, func ) in [ ( :Sin, sin ), ( :Cos, cos ), ( :Tan, tan ), ( :Cot, cot ), ( :Tanh, tanh ), ( :Coth, coth ),
                             ( :Log, log ), ( :Exp, exp ), ( :Sqrt, sqrt ) ]
    @eval ( ::typeof( $operation ) )( x::Real ) = $func( float( x ) )
end

( ::typeof( Square ) )( x::Real ) = x * x
( ::typeof( AbsoluteValue ) )( x::Real ) = abs( x )
( ::typeof( SignFloat ) )( x::Real ) = Int( sign( x ) )
( ::typeof( Maximum ) )( a::Real, b::Real ) = max( a, b )
( ::typeof( Minimum ) )( a::Real, b::Real ) = min( a, b )

# Julia counterpart of AsFunction( vars, str ): str is an expression in the variables vars
function AsFunctionFromString( vars, str )
    variables = join( vars, ", " ) * ( length( vars ) == 1 ? "," : "" )
    func = Core.eval( @__MODULE__, Meta.parse( "( " * variables * " ) -> " * str ) )
    return function ( vec )
        @assert length( vec ) == length( vars )
        return Base.invokelatest( func, vec... )
    end
end


DiagonalMat( list ) = [ [ i == j ? list[i] : 0 for j in 1:length( list ) ] for i in 1:length( list ) ]

# GAP's * on lists of lists is the matrix product
MatrixProduct( a, b ) = [ [ sum( a[i][k] * b[k][j] for k in 1:length( b ) ) for j in 1:length( b[1] ) ] for i in 1:length( a ) ]

function Combinations( list, k )
    result = Vector{ Vector{ eltype( list ) } }()
    chosen = Int[]
    function choose( start )
        if length( chosen ) == k
            push!( result, collect( list )[ chosen ] )
            return
        end
        for i in start:length( list )
            push!( chosen, i )
            choose( i + 1 )
            pop!( chosen )
        end
    end
    choose( 1 )
    return result
end

# Julia cannot unbind or lock globals; DeclareSynonym above simply reassigns them
MakeReadWriteGlobal( name ) = nothing
UnbindGlobal( name ) = nothing

# Julia counterparts of the functions of the GAP package IO used for the Python integration
IsExistingFile( path ) = isfile( path )
IO_File( path, mode = "r" ) = open( path, mode )
IO_Write( file, string ) = write( file, string )
IO_Close( file ) = close( file )
IO_ReadUntilEOF( file ) = read( file, String )
IO_ReadLines( stream ) = readlines( stream; keep = true )
IO_FindExecutable( name ) = Sys.which( name )

# runs the process to completion and returns its (already filled) standard streams
function IO_Popen3( executable, arguments )
    out = IOBuffer()
    err = IOBuffer()
    run( pipeline( ignorestatus( Cmd( String[ executable; arguments ] ) ); stdout = out, stderr = err ) )
    seekstart( out )
    seekstart( err )
    return ( stdin = IOBuffer(), stdout = out, stderr = err )
end
