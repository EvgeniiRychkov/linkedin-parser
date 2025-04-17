require "nokogiri"
require "net/http"
require "uri"

BAD_WORDS = %w[support security infrastructure lead architect manager director staff reliability principal systems analyst devops advisor cloud quality assurance automation consultant test platform]
KEY_WORDS = %w[rails react javascript html postgresql software web developer]

def parse_linkedin_job(link)
  return if Job.exists?(url: link)

  url = URI.parse(link)
  response = Net::HTTP.get_response(url)

  if response.is_a?(Net::HTTPSuccess)
    html = response.body
    doc = Nokogiri::HTML(html)

    description_source = doc.at_css(".show-more-less-html__markup.relative")
    description_html = description_source&.inner_html&.strip
    description_text = description_source&.text&.strip

    company_link_node = doc.at_css("a.topcard__org-name-link")
    company_name = company_link_node&.text&.strip
    company_url = company_link_node&.[]("href")

    company = Company.find_or_initialize_by(url: company_url)
    if company.new_record?
      company.name = company_name
      company.save!
    end

    title = doc.at_css("h1.top-card-layout__title").text.strip

    if BAD_WORDS.any? { |word| title.downcase.include?(word) }
      return
    end

    keyword_count = KEY_WORDS.count { |word| description_text.downcase.include?(word) }

    Job.create!(
      title: title,
      description_html: description_html,
      description: description_text,
      url: link,
      company: company,
      status: description_text.downcase.include?("ruby") && keyword_count > 0 ? nil : "not_a_fit",
      keyword_count: keyword_count
    )

  else
    puts "Ошибка: #{response.code} #{response.message}"
  end
end

namespace :job do
  desc "Распарсить HTML-файл и получить ссылки на вакансии"
  task pull_jobs: :environment do
    url_string = "https://www.linkedin.com/jobs/search/?currentJobId=4206860459&f_TPR=r1900&keywords=ruby&origin=JOB_SEARCH_PAGE_JOB_FILTER"
    url = URI.parse(url_string)
    response = Net::HTTP.get_response(url)

    unless response.is_a?(Net::HTTPSuccess)
      puts "Ошибка загрузки: #{response.code} #{response.message}"
      next
    end

    html = response.body
    doc = Nokogiri::HTML(html)

    job_links = doc.css("a.base-card__full-link").map do |a|
      href = a["href"]
      uri = URI.parse(href)
      uri.query = nil
      uri.fragment = nil
      uri.to_s
    end.uniq

    puts "Найдено #{job_links.size} вакансий:"
    job_links.each do |link|
      puts link
      parse_linkedin_job(link)
    end
  end
end
