export RangeSet, eachrange

# A set of integers represented by sorted, nonempty, mutually disjoint, and nonadjacent
# ranges
struct RangeSet{T <: Integer} <: AbstractSet{T}
    ranges::Vector{UnitRange{T}}

    RangeSet(Rs::Vector{UnitRange{T}}) where {T <: Integer} =
        new{T}(consolidate_ranges(Rs))
end

RangeSet(r::UnitRange{T}) where {T <: Integer} = RangeSet([r])
RangeSet{T}() where {T <: Integer} = RangeSet(UnitRange{T}[])
RangeSet() = RangeSet{Int}()


### Set-Like Behaviour ###

Base.isempty(S::RangeSet) = isempty(S.ranges)
Base.length(S::RangeSet) = sum(length, S.ranges; init = 0)

Base.in(x::Integer, S::RangeSet) = any(r -> x ∈ r, S.ranges)

Base.iterate(S::RangeSet, state...) =
    iterate(Iterators.flatten(S.ranges), state...)

Base.:(==)(A::RangeSet, B::RangeSet) = A.ranges == B.ranges


### Custom Iteration ###

eachrange(S::RangeSet) = S.ranges


### Mutation Behaviour ###

# Insert an integer as a singleton range
function Base.push!(S::RangeSet{T}, x::Integer) where {T <: Integer}
    n = convert(T, x)
    return union!(S, n:n)
end

function Base.empty!(S::RangeSet)
    empty!(S.ranges)
    return S
end

Base.copy(S::RangeSet) = RangeSet(S.ranges)


### Display ###

function Base.show(io::IO, S::RangeSet)
    print(io, "RangeSet(")
    show(io, S.ranges)
    print(io, ")")
end

Base.show(io::IO, ::MIME"text/plain", S::RangeSet) = show(io, S)
