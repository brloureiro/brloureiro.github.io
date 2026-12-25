# Course schedules: turns the schedule table of a course page into a calendar
# grouped by month. Write it as an ordinary Markdown table with the columns
# Date, Lecture Topic, Materials and dates such as "Sept 09".
# Other tables are left as they are.

module CourseSchedule
  MONTHS = %w[January February March April May June July August September
              October November December].to_h { |m| [m[0, 3].downcase, m] }.freeze
  HEADERS = ["date", "lecture topic", "materials"].freeze
  OFF = /\A(no class|holiday|reading week)/i.freeze

  module_function

  def text(html)
    clean(html.gsub(/<[^>]+>/, ""))
  end

  # Empty cells hold a non-breaking space, which must count as blank.
  def clean(html)
    html.gsub(/&nbsp;|&#160;|&#xa0;|\u00a0/i, " ").gsub(/\s+/, " ").strip
  end

  def lines(cell)
    clean(cell).split(%r{<br\s*/?>}i).map { |l| l.strip.sub(/\A- /, "").strip }.reject(&:empty?)
  end

  def materials(cell)
    items = lines(cell).flat_map { |l| l.split(%r{(?<=</a>)\s*&(?:amp;)?\s*(?=<a\b)}i) }
    long = items.any? { |i| text(i).length > 12 }
    items.join(long ? "<br>" : '<span class="schedule__sep">·</span>')
  end

  def row(cells)
    date = text(cells[0]).match(/\A([[:alpha:]]{3,})\.? (\d{1,2})\z/)
    month = date && MONTHS[date[1][0, 3].downcase]
    return unless month

    topics = lines(cells[1])
    off = text(topics.first.to_s).match?(OFF) ? ' class="is-off"' : ""
    [month, "<li#{off}><span class=\"schedule__day\">#{date[2].to_i}</span>" \
            "<span class=\"schedule__topic\">#{topics.join('<br>')}</span>" \
            "<span class=\"schedule__materials\">#{materials(cells[2])}</span></li>"]
  end

  def convert(table)
    # \b keeps <thead> from matching as a header cell.
    headers = table.scan(%r{<th\b[^>]*>(.*?)</th>}mi).map { |c| text(c[0]).downcase }
    return table unless headers == HEADERS

    body = table.scan(%r{<tr\b[^>]*>(.*?)</tr>}mi)
                .map { |r| r[0].scan(%r{<td\b[^>]*>(.*?)</td>}mi).flatten }
                .reject(&:empty?)
    return table if body.empty? || body.any? { |cells| cells.size != 3 }

    rows = body.map { |cells| row(cells) }
    return table unless rows.all?

    months = rows.chunk_while { |a, b| a[0] == b[0] }.map do |group|
      "<div class=\"schedule__month\">\n<h3>#{group[0][0]}</h3>\n<ol>\n" \
        "#{group.map(&:last).join("\n")}\n</ol>\n</div>"
    end
    "<div class=\"schedule\">\n#{months.join("\n")}\n</div>"
  end
end

Jekyll::Hooks.register :pages, :post_convert do |page|
  next unless page.url.start_with?("/teaching/")

  page.content = page.content.gsub(%r{<table\b.*?</table>}mi) { |t| CourseSchedule.convert(t) }
end
