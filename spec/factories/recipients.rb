FactoryBot.define do
  factory :recipient do
    name { Faker::Name.name }
    email { Faker::Internet.email }
    status { 'queued' }
    campaign

    trait :sent do
      status { 'sent' }
    end

    trait :failed do
      status { 'failed' }
    end
  end
end
