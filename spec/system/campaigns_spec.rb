require 'rails_helper'

RSpec.describe 'Campaign Management', type: :system do
  let(:campaign) { create(:campaign, :with_recipients) }

  describe 'Viewing campaign dashboard' do
    it 'displays all campaigns with their details' do
      campaign
      visit campaigns_path

      expect(page).to have_content('Campaign Dashboard')
      expect(page).to have_content(campaign.title)
      expect(page).to have_content("#{campaign.total_count} recipients")
      expect(page).to have_content("Sent #{campaign.sent_count}")
      expect(page).to have_content(campaign.status.capitalize)
    end

    it 'shows empty state when no campaigns exist' do
      visit campaigns_path

      expect(page).to have_content('No campaigns yet.')
      expect(page).to have_content('Create your first campaign to get started.')
    end
  end

  describe 'Creating a campaign' do
    it 'creates a campaign with recipients successfully' do
      visit campaigns_path
      click_link 'New Campaign'

      expect(page).to have_content('New Campaign')

      fill_in 'Title', with: 'Marketing Campaign 2024'
      
      within(find('.nested-container')) do
        fill_in 'Full name', with: 'John Doe', match: :first
        fill_in 'email@example.com', with: 'john@example.com', match: :first
      end

      click_button 'Create Campaign'

      expect(page).to have_content('Marketing Campaign 2024')
      expect(page).to have_content('John Doe')
      expect(page).to have_content('john@example.com')
    end

    it 'adds multiple recipients to a campaign' do
      visit new_campaign_path

      fill_in 'Title', with: 'Multi Recipient Campaign'

      within(find('.nested-container')) do
        fill_in 'Full name', with: 'Alice Smith', match: :first
        fill_in 'email@example.com', with: 'alice@example.com', match: :first
      end

      click_button 'Add Recipient'

      within(all('.nested-container > div').last) do
        fill_in 'Full name', with: 'Bob Johnson'
        fill_in 'email@example.com', with: 'bob@example.com'
      end

      click_button 'Create Campaign'

      expect(page).to have_content('Alice Smith')
      expect(page).to have_content('alice@example.com')
      expect(page).to have_content('Bob Johnson')
      expect(page).to have_content('bob@example.com')
    end
  end

  describe 'Viewing campaign details' do
    it 'shows campaign information and recipients' do
      visit campaign_path(campaign)

      expect(page).to have_content(campaign.title)
      expect(page).to have_content('Status')
      expect(page).to have_content(campaign.status.capitalize)

      campaign.recipients.each do |recipient|
        expect(page).to have_content(recipient.name)
        expect(page).to have_content(recipient.email)
      end
    end
  end

  describe 'Starting a campaign' do
    it 'starts a pending campaign successfully' do
      pending_campaign = create(:campaign, :with_recipients, status: 'pending')

      visit campaign_path(pending_campaign)

      expect(page).to have_content('Start Campaign')
      click_link 'Start Campaign'

      expect(page).to have_content('Queued')
    end
  end

  describe 'Campaign navigation' do
    it 'navigates between pages correctly' do
      campaign

      visit campaigns_path
      click_link 'New Campaign'
      expect(page).to have_current_path(new_campaign_path)

      click_link 'Back to Campaigns'
      expect(page).to have_current_path(campaigns_path)
      
      click_link campaign.title
      expect(page).to have_current_path(campaign_path(campaign))
    end
  end
end
