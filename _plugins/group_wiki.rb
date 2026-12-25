# Shows the group wiki at /wiki/.
#
# The wiki is a separate, PRIVATE repository, which holds both its pages and its
# look. After building the website, this builds the wiki too, on its own: nothing
# of the website (styles, layouts, plugins) goes into it. The same file works in
# any Jekyll website.
#
# The wiki is read from _wiki/, or from the folder in $WIKI_DIR. Without either,
# the website is built without it. For safety, Jekyll runs in its safe mode: what
# is in the wiki's repository can change the wiki, but cannot run code here.
#
# LaTeX works as in a paper: $...$, $$...$$ and \begin{align}...\end{align}.
#
# With `jekyll serve`, edits to the wiki show up after a few seconds, once you
# reload the page.

require "fileutils"
require "tmpdir"

module GroupWiki
  LOCK = Mutex.new

  def self.folder(site)
    [ENV["WIKI_DIR"], File.join(site.source, "_wiki")].compact.find { |dir| File.file?(File.join(dir, "index.md")) }
  end

  # Protects formulas from Markdown, which would read the | * _ and \\ in them:
  # $...$ becomes $$...$$ (what Jekyll expects) and \begin{...} blocks are left
  # as they are. Code is not touched.
  BLOCK = /^[ \t]*(\\begin\{(equation|align|gather|multline|alignat|flalign|eqnarray|split)\*?\}.*?\\end\{\2\*?\})[ \t]*$/m.freeze
  FENCE = /^(```|~~~)[^\n]*\n.*?^\1[ \t]*$/m.freeze
  INLINE = /(\$\$.+?\$\$)|(`+)(.+?)\2|(?<![\\$])\$(?=[^\s$])((?:\\.|[^$\n`]|\n(?!\s*\n))+?)(?<![\s\\])\$(?!\$)/m.freeze

  def self.latex(text)
    kept = []
    keep = ->(block) { kept << block; "@@KEPT#{kept.size - 1}@@" }
    text = text.gsub(FENCE) { keep.call(Regexp.last_match(0)) }
    text = text.gsub(BLOCK) { keep.call("\n\n<div class=\"math-block\">\n#{Regexp.last_match(1).gsub("&", "&amp;").gsub("<", "&lt;").gsub(">", "&gt;")}\n</div>\n\n") }
    text = text.gsub(INLINE) do
      match = Regexp.last_match
      math = match[4] || (match[1] unless match[1].to_s.include?("\n"))
      next match[0] unless math

      math = math.gsub("\\|", "\\Vert ").gsub(/(?<!\\)\|/, "\\vert ")
      match[4] ? "$$#{math}$$" : math
    end
    text.gsub(/@@KEPT(\d+)@@/) { kept[Regexp.last_match(1).to_i] }
  end

  def self.build(wiki, site)
    LOCK.synchronize do
      # The real path: on a Mac the temporary folder is a link, which safe mode refuses.
      Dir.mktmpdir("group-wiki", File.realpath(Dir.tmpdir)) do |tmp|
        copy = File.join(tmp, "src", "_wiki")
        FileUtils.mkdir_p(copy)
        Dir.children(wiki).each { |name| FileUtils.cp_r(File.join(wiki, name), copy) unless name.start_with?(".") }

        Dir.glob("#{copy}/**/*.md").each do |file|
          text = File.read(file, encoding: "UTF-8")
          File.write(file, latex(text)) if text.include?("$") || text.include?("\\begin{")
        end

        # These settings win over those of the wiki.
        config = File.join(tmp, "website.yml")
        File.write(config, { "url" => site.config["url"], "baseurl" => site.config["baseurl"], "whitelist" => [], "theme" => nil }.to_yaml)

        built = system(
          { "JEKYLL_NO_BUNDLER_REQUIRE" => "true" }, # no plugin of the website
          "bundle", "exec", "jekyll", "build", "--safe", "--quiet", "--disable-disk-cache",
          "--source", File.join(tmp, "src"), "--destination", File.join(tmp, "out"),
          "--config", "#{File.join(copy, "_style", "config.yml")},#{config}"
        )
        unless built && File.file?(File.join(tmp, "out", "wiki", "index.html"))
          raise "The group wiki could not be built (see the message above)."
        end

        target = File.join(site.dest, "wiki")
        FileUtils.rm_rf(target)
        FileUtils.cp_r(File.join(tmp, "out", "wiki"), target)
      end
    end
    Jekyll.logger.info "Group wiki:", "built from #{wiki}"
  end

  # The time of the last change, to notice edits while the website is served.
  def self.last_change(wiki)
    Dir.glob("#{wiki}/**/{*,.*}").map { |file| File.mtime(file).to_f rescue 0 }.push(0).max
  end

  def self.watch(wiki, site)
    return if @watching

    @watching = Thread.new do
      seen = last_change(wiki)
      loop do
        sleep 2
        now = last_change(wiki)
        next if now == seen

        seen = now
        begin
          build(wiki, site)
        rescue StandardError => e
          Jekyll.logger.error "Group wiki:", e.message
        end
      end
    end
  end
end

Jekyll::Hooks.register :site, :post_write do |site|
  wiki = GroupWiki.folder(site)
  if wiki && site.config.dig("group_wiki", "enabled")
    GroupWiki.build(File.realpath(wiki), site)
    GroupWiki.watch(File.realpath(wiki), site) if site.config["watch"] || site.config["serving"]
  end
end
