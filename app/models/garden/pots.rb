class Garden
  # Builds a garden's pots: one per member, holding their contributions. Bees are
  # the members waiting on a share (claims on an open distribution, and dividends
  # not yet confirmed received); each confirmed dividend is a flower.
  class Pots
    Pot = Data.define(:member, :grown, :open_distribution, :bees, :flowers)
    Bee = Data.define(:key, :member)

    # Selects the distribution's contributor alongside each row, as contributor_id.
    CONTRIBUTOR = 'contributions.member_id AS contributor_id'.freeze

    def initialize(garden)
      @garden = garden
    end

    # A pot for each member, in the order they joined.
    def to_a
      @garden.garden_memberships.includes(:member).order(:id).map { |membership| pot_for(membership.member) }
    end

    private

    def pot_for(member)
      Pot.new(member:, grown: contributors.include?(member.id), open_distribution: open_distributions[member.id],
              bees: bees.fetch(member.id, []), flowers: flowers.fetch(member.id, []))
    end

    def contributors
      @contributors ||= @garden.contributions.distinct.pluck(:member_id).to_set
    end

    def bees
      @bees ||= claim_bees.merge(unpaid_bees) { |_, claims, dividends| claims + dividends }
    end

    def flowers
      @flowers ||= dividends.paid_out.group_by(&:contributor_id)
    end

    def open_distributions
      @open_distributions ||= @garden.distributions.where(closed_at: nil).joins(:contribution).order(:number)
        .select("distributions.*, #{CONTRIBUTOR}").index_by(&:contributor_id)
    end

    def claim_bees
      claims = Claim.joins(distribution: :contribution)
        .where(distributions: { garden_id: @garden.id, closed_at: nil })
        .includes(:member).order(:created_at, :id).select("claims.*, #{CONTRIBUTOR}")
      bees_by_contributor(claims, 'claim')
    end

    def unpaid_bees
      bees_by_contributor(dividends.where.not(status: :paid_out), 'dividend')
    end

    def bees_by_contributor(records, kind)
      records.group_by(&:contributor_id).transform_values do |group|
        group.map { |record| Bee.new(key: "#{kind}_#{record.id}", member: record.member) }
      end
    end

    def dividends
      Dividend.in_garden(@garden).joins(amount: { distribution: :contribution })
        .includes(:member).order(:created_at, :id).select("dividends.*, #{CONTRIBUTOR}")
    end
  end
end
