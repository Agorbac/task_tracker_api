require 'rails_helper'

RSpec.describe DailyTasksQuery do
  describe '#call' do
    let(:start_date) { Date.new(2023, 10, 24) }
    let(:end_date) { Date.new(2023, 10, 26) }

    context 'with a daily task' do
      let!(:task) do
        Task.create!(
          title: 'Daily Check',
          start_date: Time.utc(2023, 10, 24, 10, 0),
          recurrence_type: 'daily',
          recurrence_params: { 'interval' => 1 }
        )
      end

      it 'returns occurrences for every day in the range' do
        result = described_class.new(start_date, end_date).call

        expect(result.size).to eq(3)
        expect(result.pluck(:date)).to contain_exactly(Date.new(2023, 10, 24), Date.new(2023, 10, 25),
                                                       Date.new(2023, 10, 26))
        expect(result.first[:status]).to eq('pending')
      end

      it 'merges existing task instances overrides' do
        TaskInstance.create!(
          task: task,
          date: Date.new(2023, 10, 25),
          status: 'done',
          time_override: Time.utc(2023, 10, 25, 12, 0)
        )

        result = described_class.new(start_date, end_date).call
        override_day = result.find { |r| r[:date] == Date.new(2023, 10, 25) }

        expect(override_day[:status]).to eq('done')
        expect(override_day[:time]).to eq(Time.utc(2023, 10, 25, 12, 0))
      end
    end

    context 'with a not_repeating task' do
      let!(:task) do
        Task.create!(
          title: 'One-time',
          start_date: Time.utc(2023, 10, 25, 9, 0),
          recurrence_type: 'not_repeating'
        )
      end

      it 'returns only one occurrence on start_date' do
        result = described_class.new(start_date, end_date).call
        expect(result.size).to eq(1)
        expect(result.first[:date]).to eq(Date.new(2023, 10, 25))
      end
    end

    context 'with a monthly_day task' do
      let!(:task) do
        Task.create!(
          title: 'Monthly on 1st and 15th',
          start_date: Time.utc(2023, 9, 1),
          recurrence_type: 'monthly_day',
          recurrence_params: { 'days' => [1, 15] }
        )
      end
      let(:start_date) { Date.new(2023, 10, 1) }
      let(:end_date) { Date.new(2023, 10, 31) }

      it 'returns occurrences on the specified days' do
        result = described_class.new(start_date, end_date).call
        dates = result.pluck(:date)
        expect(dates).to include(Date.new(2023, 10, 1), Date.new(2023, 10, 15))
        expect(dates).not_to include(Date.new(2023, 10, 2))
      end
    end

    context 'with a specific_dates task' do
      let!(:task) do
        Task.create!(
          title: 'Specific dates',
          start_date: Time.utc(2023, 1, 1),
          recurrence_type: 'specific_dates',
          recurrence_params: { 'dates' => %w[2023-10-25 2023-10-30] }
        )
      end
      let(:start_date) { Date.new(2023, 10, 1) }
      let(:end_date) { Date.new(2023, 10, 31) }

      it 'returns occurrences only on the specified dates' do
        result = described_class.new(start_date, end_date).call
        dates = result.pluck(:date)
        expect(dates).to contain_exactly(Date.new(2023, 10, 25), Date.new(2023, 10, 30))
      end
    end

    context 'with an even_odd task' do
      let!(:task_even) do
        Task.create!(
          title: 'Even days',
          start_date: Time.utc(2023, 10, 1),
          recurrence_type: 'even_odd',
          recurrence_params: { 'type' => 'even' }
        )
      end
      let!(:task_odd) do
        Task.create!(
          title: 'Odd days',
          start_date: Time.utc(2023, 10, 1),
          recurrence_type: 'even_odd',
          recurrence_params: { 'type' => 'odd' }
        )
      end
      let(:start_date) { Date.new(2023, 10, 1) }
      let(:end_date) { Date.new(2023, 10, 4) } # 1,2,3,4

      it 'returns even day occurrences' do
        result = described_class.new(start_date, end_date).call
        even_dates = result.select { |r| r[:title] == 'Even days' }.pluck(:date)
        expect(even_dates).to contain_exactly(Date.new(2023, 10, 2), Date.new(2023, 10, 4))
      end

      it 'returns odd day occurrences' do
        result = described_class.new(start_date, end_date).call
        odd_dates = result.select { |r| r[:title] == 'Odd days' }.pluck(:date)
        expect(odd_dates).to contain_exactly(Date.new(2023, 10, 1), Date.new(2023, 10, 3))
      end
    end

    # --- Task does not occur before start_date ---
    context 'when range is before task start_date' do
      let!(:task) do
        Task.create!(
          title: 'Future task',
          start_date: Time.utc(2023, 12, 1),
          recurrence_type: 'daily',
          recurrence_params: { 'interval' => 1 }
        )
      end
      let(:start_date) { Date.new(2023, 10, 1) }
      let(:end_date) { Date.new(2023, 10, 31) }

      it 'returns no occurrences' do
        result = described_class.new(start_date, end_date).call
        expect(result).to be_empty
      end
    end

    # --- Status filter (in controller, but we test query returns all) ---
    context 'with cancelled instance' do
      let!(:task) do
        Task.create!(
          title: 'Cancelled task',
          start_date: Time.utc(2023, 10, 24),
          recurrence_type: 'daily',
          recurrence_params: { 'interval' => 1 }
        )
      end
      let!(:instance) do
        TaskInstance.create!(task: task, date: Date.new(2023, 10, 25), status: 'cancelled')
      end

      it 'returns cancelled status in occurrence' do
        result = described_class.new(start_date, end_date).call
        day = result.find { |r| r[:date] == Date.new(2023, 10, 25) }
        expect(day[:status]).to eq('cancelled')
      end
    end
  end
end
