# UnorderedPair was inspired by and adapted from:
#   github.com/jump-dev/JuMP.jl/blob/454c8402/src/quad_expr.jl#L18-L46

export UnorderedPair

struct UnorderedPair{T}
    a::T
    b::T
end

UnorderedPair(a, b) =
    UnorderedPair{promote_type(typeof(a), typeof(b))}(a, b)

Base.hash(p::UnorderedPair, h::UInt) =
    hash(hash(p.a) + hash(p.b), h)

Base.:(==)(p::UnorderedPair, q::UnorderedPair) =
    (p.a == q.a && p.b == q.b) ||
    (p.a == q.b && p.b == q.a)

Base.isequal(p::UnorderedPair, q::UnorderedPair) =
    (isequal(p.a, q.a) && isequal(p.b, q.b)) ||
    (isequal(p.a, q.b) && isequal(p.b, q.a))

Base.length(::UnorderedPair) = 2
Base.eltype(::Type{UnorderedPair{T}}) where {T} = T
Base.iterate(p::UnorderedPair, state::Int = 1) =
    iterate((p.a, p.b), state)
