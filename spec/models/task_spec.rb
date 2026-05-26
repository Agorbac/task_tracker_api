require 'rails_helper'

RSpec.describe Task, type: :model do
  describe 'validations' do
    it 'requires title' do
      task = build(:task, title: nil)
      expect(task).not_to be_valid
      expect(task.errors[:title]).to include("can't be blank")
    end

    it 'requires start_date' do
      task = build(:task, start_date: nil)
      expect(task).not_to be_valid
      expect(task.errors[:start_date]).to include("can't be blank")
    end

    context 'daily recurrence' do
      it 'is valid with positive interval' do
        task = build(:task, recurrence_type: 'daily', recurrence_params: { 'interval' => 2 })
        expect(task).to be_valid
      end

      it 'is invalid with zero interval' do
        task = build(:task, recurrence_type: 'daily', recurrence_params: { 'interval' => 0 })
        expect(task).not_to be_valid
        expect(task.errors[:recurrence_params]).to include('must include valid interval')
      end
    end

    context 'monthly_day recurrence' do
      it 'is valid with array of days' do
        task = build(:task, recurrence_type: 'monthly_day', recurrence_params: { 'days' => [5, 20] })
        expect(task).to be_valid
      end

      it 'is invalid with empty days' do
        task = build(:task, recurrence_type: 'monthly_day', recurrence_params: { 'days' => [] })
        expect(task).not_to be_valid
      end

      it 'is invalid with out-of-range days' do
        task = build(:task, recurrence_type: 'monthly_day', recurrence_params: { 'days' => [0, 32] })
        expect(task).not_to be_valid
      end
    end

    context 'specific_dates recurrence' do
      it 'is valid with proper dates' do
        task = build(:task, recurrence_type: 'specific_dates',
                            recurrence_params: { 'dates' => %w[2026-01-01 2026-02-01] })
        expect(task).to be_valid
      end

      it 'is invalid with malformed dates' do
        task = build(:task, recurrence_type: 'specific_dates', recurrence_params: { 'dates' => ['01-01-2026'] })
        expect(task).not_to be_valid
      end

      it 'is invalid with empty dates' do
        task = build(:task, recurrence_type: 'specific_dates', recurrence_params: { 'dates' => [] })
        expect(task).not_to be_valid
      end
    end

    context 'even_odd recurrence' do
      it 'is valid with even/odd type' do
        task = build(:task, recurrence_type: 'even_odd', recurrence_params: { 'type' => 'even' })
        expect(task).to be_valid
      end

      it 'is invalid with wrong type' do
        task = build(:task, recurrence_type: 'even_odd', recurrence_params: { 'type' => 'weekly' })
        expect(task).not_to be_valid
      end
    end
  end
end
