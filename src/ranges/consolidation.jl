export consolidate_ranges, consolidate_ranges!

# Consolidate overlapping and adjacent ranges in place, discarding empty ranges.
#
# See implementations:
#   - github.com/jakewilliami/advent-of-code/blob/378e8f4a/2025/day05/day05.jl#L79-L117
#   - github.com/jakewilliami/advent-of-code/blob/493272d8/2026/day11/day11.jl#L155-L183
function consolidate_ranges!(
    Rs::Vector{UnitRange{T}}; adjacent::Bool = true
) where {T <: Integer}
    filter!(!isempty, Rs)
    isempty(Rs) && return Rs

    # Sorting by the starting endpoints allows us to consolidate the ranges
    # in a single pass.
    sort!(Rs; by = first)

    i = 1
    for j in 2:length(Rs)
        r₁, r₂ = Rs[i], Rs[j]
        hi, lo = last(r₁), first(r₂)

        # Merge overlapping or adjacent ranges.  Check for overlap first
        # to avoid integer overflow when checking for adjacency.
        if hi >= lo || (adjacent && hi == lo - one(T))
            Rs[i] = first(r₁):max(last(r₁), last(r₂))
        else
            # The ranges cannot be consolidated; advance to the next range
            i += 1
            Rs[i] = r₂
        end
    end

    return resize!(Rs, i)
end

consolidate_ranges(Rs::Vector{UnitRange{T}}; kwargs...) where {T <: Integer} =
    consolidate_ranges!(copy(Rs); kwargs...)
