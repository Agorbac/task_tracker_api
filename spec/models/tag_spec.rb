require 'rails_helper'

RSpec.describe Tag, type: :model do
  describe 'validations' do
    it 'requires name' do
      tag = described_class.new(name: nil)
      expect(tag).not_to be_valid
      expect(tag.errors[:name]).to include("can't be blank")
    end

    it 'requires unique name' do
      described_class.create!(name: 'уникальный', is_system: false)
      dup = described_class.new(name: 'уникальный')
      expect(dup).not_to be_valid
      expect(dup.errors[:name]).to include('has already been taken')
    end
  end

  describe 'system tag protection' do
    let!(:system_tag) { described_class.find_or_create_by!(name: 'отчетность') { |t| t.is_system = true } }

    it 'prevents update of system tag' do
      system_tag.name = 'новое имя'
      expect(system_tag.save).to be false
      expect(system_tag.errors[:base]).to include('System tags cannot be modified or deleted')
    end

    it 'prevents deletion of system tag' do
      expect { system_tag.destroy! }.to raise_error(ActiveRecord::RecordNotDestroyed)
    end
  end
end
