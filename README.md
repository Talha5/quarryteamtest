# Campaign Dispatcher

A Rails 8 proof-of-concept for automated customer feedback collection with real-time progress tracking.

## Features

- **Campaign Management**: Create and manage email/SMS campaigns
- **Background Processing**: Sidekiq-powered asynchronous dispatch with simulated delays
- **Real-time Updates**: Live progress tracking using Turbo Streams and Frames
- **Professional UI**: Tailwind CSS-powered responsive interface
- **Job Monitoring**: Sidekiq Web UI for background job oversight

## Technology Stack

- **Ruby on Rails 8.0.4** - Latest Rails with modern conventions
- **PostgreSQL** - Production-grade database
- **Sidekiq + Redis** - Background job processing
- **Hotwire (Turbo + Stimulus)** - Real-time UI updates without JavaScript frameworks
- **Tailwind CSS** - Utility-first styling
- **RSpec** - Testing framework (configured but not implemented in POC)

## Architecture Decisions

### Real-time Implementation
- **Turbo Streams** for individual recipient status updates
- **Turbo Frames** for campaign progress bars
- Minimal Stimulus usage - letting Turbo do the heavy lifting
- ActionCable integration through Turbo Streams Channel

### Background Processing
- **Sidekiq** for reliable job queuing with Redis
- Simulated email/SMS sending with `sleep(rand(1..3))` delays
- 10% random failure rate to demonstrate error handling
- Individual recipient status tracking with database updates

### Data Modeling
- Normalized schema with proper associations
- Campaign status: `pending`, `processing`, `completed`
- Recipient status: `queued`, `sent`, `failed`
- Proper validation and scoped queries for performance

## Quick Start

### Prerequisites
- Ruby 3.4.1
- PostgreSQL
- Redis
- Node.js (for Tailwind CSS)

### Installation

1. **Clone and setup**:
   ```bash
   git clone <repository-url>
   cd quarryteamtest
   bundle install
   ```

2. **Database setup**:
   ```bash
   rails db:create db:migrate
   ```

3. **Start services**:
   ```bash
   # Start Redis
   brew services start redis  # macOS
   # or: sudo systemctl start redis  # Linux
   
   # Start all services (development)
   foreman start -f Procfile.dev
   ```

4. **Access the application**:
   - Rails app: http://localhost:3000
   - Sidekiq Web UI: http://localhost:3000/sidekiq

### Manual Service Startup

If not using Foreman:

```bash
# Terminal 1: Rails server
rails server

# Terminal 2: Sidekiq worker
bundle exec sidekiq

# Terminal 3: Tailwind CSS watcher
bin/rails tailwindcss:watch
```

## Usage

1. **Create a Campaign**: Click "New Campaign" and add recipients
2. **Start Dispatch**: Click "Start Campaign" to begin background processing
3. **Watch Progress**: Real-time updates show recipient status and progress bar
4. **Monitor Jobs**: Visit `/sidekiq` for job queue insights

## File Structure

```
app/
├── models/
│   ├── campaign.rb           # Campaign model with progress helpers
│   └── recipient.rb          # Recipient model with status scopes
├── jobs/
│   └── dispatch_campaign_job.rb  # Background job with Turbo updates
├── controllers/
│   └── campaigns_controller.rb     # CRUD + campaign dispatch
└── views/
    ├── campaigns/           # Campaign management UI
    │   ├── index.html.erb   # Dashboard with campaign list
    │   ├── show.html.erb    # Real-time campaign monitoring
    │   └── new.html.erb     # Campaign creation form
    └── recipients/
        └── _recipient.html.erb    # Individual recipient display
```

## Future Improvements (40-hour roadmap)

### Enhanced Functionality
- **Email/SMS Integration**: Real SendGrid/Twilio integration
- **Campaign Templates**: Reusable message templates
- **Recipient Groups**: Segment recipients by tags/categories
- **Scheduling**: Schedule campaigns for future delivery
- **A/B Testing**: Test different message variations

### Reliability & Performance
- **Job Retries**: Exponential backoff for failed deliveries
- **Batch Processing**: Process recipients in batches for better performance
- **Database Optimization**: Add indexes for high-volume campaigns
- **Error Handling**: Webhook failures, provider outages

### User Experience
- **Export Reports**: CSV/PDF delivery reports
- **Real-time Notifications**: Browser notifications for completion
- **Campaign Cloning**: Duplicate successful campaigns
- **Recipient Import**: Bulk CSV import functionality

### Monitoring & Analytics
- **Delivery Analytics**: Open rates, click tracking
- **Performance Metrics**: Processing time, success rates
- **Alerting**: Failed campaign notifications
- **Audit Logs**: Complete activity history

### Architecture Enhancements
- **Microservices**: Separate delivery service
- **API Endpoints**: RESTful API for mobile/external integration
- **Webhooks**: Callbacks for delivery status
- **Multi-tenancy**: Support multiple organizations

## Development Notes

- Follows Rails conventions and "The Rails Way"
- Minimal over-engineering suitable for POC
- Extensible architecture for future enhancements
- Production-ready patterns (validations, error handling, etc.)

## Performance Considerations

- Campaigns with 1000+ recipients may need batch processing
- Turbo Stream updates scale well for typical use cases
- Consider WebSocket connection limits for very large concurrent campaigns
- Database queries optimized with proper indexing for scale