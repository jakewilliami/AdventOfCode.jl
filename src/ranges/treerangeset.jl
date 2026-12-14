using DataStructures: SortedDict, deref, advance,
    beforestartsemitoken, pastendsemitoken

export TreeRangeSet, eachrange

# A set of integers represented by consolidated ranges in a balanced tree.  Each key
# represents the start of a range, and its value represents the end.
struct TreeRangeSet{T <: Integer} <: AbstractSet{T}
    tree::SortedDict{T, T, Base.Order.ForwardOrdering}
end

TreeRangeSet{T}() where {T <: Integer} =
    TreeRangeSet{T}(SortedDict{T, T}())

TreeRangeSet() = TreeRangeSet{Int}()

function TreeRangeSet(r::UnitRange{T}) where {T <: Integer}
    return union!(TreeRangeSet{T}(), r)
end

function TreeRangeSet(Rs::Vector{UnitRange{T}}) where {T <: Integer}
    S = TreeRangeSet{T}()

    for r in Rs
        union!(S, r)
    end

    return S
end

### Operations ###

# Determine whether two ordered endpoints overlap or are adjacent.
# Short-circuiting avoids overflow when subtracting one from lo.
_touches(hi::T, lo::T) where {T <: Integer} =
    hi >= lo || hi == lo - one(T)

# Insert a range, merging only the affected entries in the tree.
function Base.union!(S::TreeRangeSet{T}, r::UnitRange{T}) where {T <: Integer}
    isempty(r) && return S

    D = S.tree
    lo, hi = extrema(r)

    # Find the last range starting at or before lo
    i = searchsortedlast(D, lo)
    before = beforestartsemitoken(D)
    after = pastendsemitoken(D)

    anchor = before

    # Check whether the preceding range can be merged
    if i != before
        a, b = deref((D, i))

        if _touches(b, lo)
            # The new range is already contained in the set
            hi <= b && return S

            lo = a
            anchor = i
        end
    end

    # Merge subsequent overlapping or adjacent ranges
    j = advance((D, i))

    while j != after
        a, b = deref((D, j))
        _touches(hi, a) || break

        hi = max(hi, b)

        # Locate the next entry before deleting the current one
        k = advance((D, j))
        delete!((D, j))
        j = k
    end

    # Extend an existing range or insert a new one
    if anchor != before
        D[anchor] = hi
    else
        D[lo] = hi
    end

    return S
end

### Remaining Functionality ###

# Iterate over constituent ranges rather than individual integers.
eachrange(S::TreeRangeSet) = (a:b for (a, b) in S.tree)

Base.isempty(S::TreeRangeSet) = isempty(S.tree)
Base.length(S::TreeRangeSet) = sum(length, eachrange(S); init = 0)

Base.iterate(S::TreeRangeSet, state...) =
    iterate(Iterators.flatten(eachrange(S)), state...)

Base.:(==)(A::TreeRangeSet, B::TreeRangeSet) =
    A.tree == B.tree

Base.copy(S::TreeRangeSet{T}) where {T <: Integer} =
    TreeRangeSet{T}(copy(S.tree))

function Base.empty!(S::TreeRangeSet)
    empty!(S.tree)
    return S
end

function Base.push!(S::TreeRangeSet{T}, x::Integer) where {T <: Integer}
    n = convert(T, x)
    return union!(S, n:n)
end

function Base.union!(A::TreeRangeSet{T}, B::TreeRangeSet{T}) where {T <: Integer}
    A === B && return A

    for r in eachrange(B)
        union!(A, r)
    end

    return A
end

function Base.in(x::T, S::TreeRangeSet{T}) where {T <: Integer}
    D = S.tree
    i = searchsortedlast(D, x)

    i == beforestartsemitoken(D) && return false

    return x <= D[i]
end

function Base.show(io::IO, S::TreeRangeSet)
    print(io, "TreeRangeSet(")
    show(io, collect(eachrange(S)))
    print(io, ")")
end

Base.show(io::IO, ::MIME"text/plain", S::TreeRangeSet) = show(io, S)
