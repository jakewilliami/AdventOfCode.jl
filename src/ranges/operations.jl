export subtract_range

# NOTE: this file contains some operations on UnitRanges, though some exist already:
#   - intersect/∩
#   - overlap(a, b) = !isempty(a ∩ b)
#   - containment (issubset/⊆)
#
# However, we also define operations on our custom RangeSet type.  Additionally, if
# you perform an operation with a RangeSet and UnitRange, the result should promote
# to a UnitRange.


function Base.union!(A::RangeSet{T}, B::RangeSet{T}) where {T <: Integer}
    A === B && return A

    append!(A.ranges, B.ranges)
    consolidate_ranges!(A.ranges)
    return A
end

# Insert a range into a consolidated range set, merging only the ranges that overlap or
# are adjacent to it.
#
# This is a specialised/efficient implementation of a much simpler version:
#   github.com/jakewilliami/AdventOfCode.jl/blob/a13bc36d/src/ranges/operations.jl#L21-L25
function Base.union!(S::RangeSet{T}, r::UnitRange{T}) where {T <: Integer}
    isempty(r) && return S

    Rs = S.ranges
    lo, hi = first(r), last(r)

    # Handle an initially empty set
    if isempty(Rs)
        push!(Rs, r)
        return S
    end

    # Fast path for ranges inserted in ascending order
    q = last(Rs)

    if lo >= first(q)
        if lo > last(q) && lo - one(T) != last(q)
            push!(Rs, r)
        else
            Rs[end] = first(q):max(last(q), hi)
        end

        return S
    end

    # Find where the new range belongs in the sorted vector
    i = searchsortedfirst(Rs, r; by = first)

    # The preceding range may also overlap or be adjacent
    if i > 1 && last(Rs[i - 1]) >= lo - one(T)
        i -= 1
    end

    # Merge all subsequent overlapping or adjacent ranges
    j = i
    while j <= length(Rs)
        q = Rs[j]

        # Stop once we encounter a range that cannot be merged
        first(q) > hi && first(q) - one(T) != hi && break

        lo = min(lo, first(q))
        hi = max(hi, last(q))
        j += 1
    end

    if i == j
        # No existing ranges were merged; insert the new range
        insert!(Rs, i, lo:hi)
    else
        # Replace the first merged range and remove the remaining ones
        Rs[i] = lo:hi
        j > i + 1 && deleteat!(Rs, (i + 1):(j - 1))
    end

    return S
end

# Batch insertion
function Base.union!(
    S::RangeSet{T}, Rs::AbstractVector{UnitRange{T}}
) where {T <: Integer}
    append!(S.ranges, Rs)
    consolidate_ranges!(S.ranges)
    return S
end

Base.union(A::RangeSet{T}, B::RangeSet{T}) where {T <: Integer} =
    union!(copy(A), B)

function Base.intersect(A::RangeSet{T}, B::RangeSet{T}) where {T <: Integer}
    Rs = UnitRange{T}[]
    i, j = 1, 1

    while i <= length(A.ranges) && j <= length(B.ranges)
        a, b = A.ranges[i], B.ranges[j]

        r = a ∩ b
        isempty(r) || push!(Rs, r)

        # Advance past whichever range ends first, as it cannot intersect any subsequent
        # ranges in the other set
        if last(a) <= last(b)
            i += 1
        else
            j += 1
        end
    end

    return RangeSet(Rs)
end

function Base.setdiff(A::RangeSet{T}, B::RangeSet{T}) where {T <: Integer}
    Rs = UnitRange{T}[]
    j = 1

    for a in A.ranges
        lo, hi = extrema(a)
        exhausted = false

        while j <= length(B.ranges)
            b = B.ranges[j]

            # Skip ranges that end before the remaining portion of a
            if last(b) < lo
                j += 1
                continue
            end

            # No subsequent range in B can overlap a
            first(b) > hi && break

            # Retain the uncovered portion before b
            lo < first(b) && push!(Rs, lo:(first(b) - one(T)))

            # The remainder of a is covered by b.  Retain b for the next iteration, as it
            # may also overlap subsequent ranges in A
            if last(b) >= hi
                exhausted = true
                break
            end

            # Continue subtracting from the remaining portion of a
            lo = last(b) + one(T)
            j += 1
        end

        # Retain any remaining uncovered portion of a
        exhausted || push!(Rs, lo:hi)
    end

    return RangeSet(Rs)
end

### Promotion Operations ###

# Promote UnitRanges in operations

Base.union(A::RangeSet{T}, b::UnitRange{T}) where {T <: Integer} =
    union(A, RangeSet(b))
Base.union(a::UnitRange{T}, B::RangeSet{T}) where {T <: Integer} =
    union(RangeSet(a), B)

Base.intersect(A::RangeSet{T}, b::UnitRange{T}) where {T <: Integer} =
    intersect(A, RangeSet(b))
Base.intersect(a::UnitRange{T}, B::RangeSet{T}) where {T <: Integer} =
    intersect(RangeSet(a), B)

Base.setdiff(A::RangeSet{T}, b::UnitRange{T}) where {T <: Integer} =
    setdiff(A, RangeSet(b))
Base.setdiff(a::UnitRange{T}, B::RangeSet{T}) where {T <: Integer} =
    setdiff(RangeSet(a), B)


# Subtract one range from another, and return a list of the remaining nonempty ranges
#
# This is similar to setdiff(::UnitRange, UnitRange), except this one is lazy, and it
# returns a RangeSet.  This function actually dispatches to setdiff(::RangeSet, UnitRange)
# which we define elsewhere.
#
# Note that subtraction of ranges also work, e.g. `(5:7) - (1:3)`.
subtract_range(a::UnitRange{T}, b::UnitRange{T}) where {T <: Integer} =
    setdiff(RangeSet(a), b)
