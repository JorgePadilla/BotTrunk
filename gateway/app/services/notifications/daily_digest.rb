# frozen_string_literal: true

module Notifications
  # One email a day, on days something happened, with the state of the business: what is still waiting,
  # what moved, what was earned. The per-order alert says "go do this now";
  # the digest is the thing you read with coffee and notice that an order from
  # yesterday is still sitting there.
  #
  # Sent by `bin/rails mail:digest` (a scheduled job), so it takes `now` and
  # never reads the clock twice.
  class DailyDigest
    WINDOW = 24.hours

    Report = Data.define(:generated_at, :queue, :oldest, :delivered, :refunded, :calls, :volume, :commission, :inquiries, :owed_hnl, :jobs, :oldest_job,
                         :outside_calls, :outside_payers, :owed_to_sellers) do
      # Nothing waiting, nothing moved, nobody outside paid, nobody asked.
      # Our own calls don't count: they are not news. A daily email that says
      # "nothing" teaches you to stop reading it, so on a quiet day none goes.
      def quiet?
        queue.empty? && jobs.empty? && delivered.empty? && refunded.empty? && inquiries.empty? &&
          outside_calls.zero? && owed_to_sellers <= 0
      end
    end

    def initialize(now: Time.current)
      @now = now
    end

    def call
      current = report
      # Sent now, not later: this runs in a cron container that exits seconds
      # from here, with nothing left alive to drain a queue.
      Deliver.now(AdminMailer.with(report: current.to_h).digest) if ApplicationMailer.admin_address && !current.quiet?
      Result.success(report: current)
    end

    # The same numbers without sending anything — for `bin/rails mail:preview`
    # and for anywhere else that wants to look at the day without mailing it.
    def report
      queue = DepositOrder.queue.to_a
      jobs = WorkOrder.queue.to_a
      calls = Call.since(since)
      Report.new(
        generated_at: @now,
        queue: queue,
        oldest: queue.first && age(queue.first.created_at),
        owed_hnl: queue.sum(&:amount_hnl),
        delivered: DepositOrder.where(status: "delivered", delivered_at: since..).order(:delivered_at).to_a,
        refunded: DepositOrder.where(status: "refunded", refunded_at: since..).order(:refunded_at).to_a,
        calls: calls.count,
        outside_calls: calls.outside.count,
        outside_payers: calls.outside.distinct.count(:payer_address),
        owed_to_sellers: Call.where.not(seller_id: nil).sum(:seller_amount) - Payout.sum(:amount),
        volume: calls.sum(:amount),
        commission: calls.sum(:commission),
        inquiries: SellerInquiry.where(created_at: since..).order(:created_at).to_a,
        jobs: jobs,
        oldest_job: jobs.first && age(jobs.first.created_at)
      )
    end

    private

    def since = @now - WINDOW

    # "19 hours", "2 days" — enough to feel late, without a timestamp to decode.
    def age(time)
      ActionController::Base.helpers.time_ago_in_words(time)
    end
  end
end
