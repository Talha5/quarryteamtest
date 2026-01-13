FactoryBot.define do
  factory :campaign do
    title { "Test Campaign #{rand(1000)}" }
    status { 'pending' }

    trait :with_recipients do
      transient do
        recipients_count { 3 }
      end

      after(:create) do |campaign, evaluator|
        create_list(:recipient, evaluator.recipients_count, campaign: campaign)
      end
    end

    trait :processing do
      status { 'processing' }
    end

    trait :completed do
      status { 'completed' }
    end
  end
end
