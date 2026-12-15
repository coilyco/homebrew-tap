class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.967.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.967.0/aos-darwin-arm64"
    sha256 "311cdb8452142d45ef70d0e8bddfbd780e66c1d0dd5c0ea87cb9038635910ead"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.967.0/aoscompose-darwin-arm64"
      sha256 "311cdb8452142d45ef70d0e8bddfbd780e66c1d0dd5c0ea87cb9038635910ead"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.967.0/aosguard-darwin-arm64"
      sha256 "b66ba65cf421e9e797361e065e63f070d61fa25d007b3fda12bf5c12109e9c1d"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.967.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "b3418c43bb52bb3286c9f57e18a6113bb27bf73b8da39ff3a27800574ca03eaa"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.967.0/aos-linux-amd64"
      sha256 "28e7084d88dd9fc26c32fa36b42166eb84d1778674aab7d19d00da0695771c4a"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.967.0/aoscompose-linux-amd64"
        sha256 "28e7084d88dd9fc26c32fa36b42166eb84d1778674aab7d19d00da0695771c4a"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.967.0/aosguard-linux-amd64"
        sha256 "c9626d576f472517945d415b88512da67c0af31199f9a4b8e61b1b790fb8d3af"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.967.0/treehouse-linux-amd64"
        sha256 "4451be39d375a3598c2fa7b2ce3dc42589e28a1c9d370fdd18ca7c5181036026"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.967.0/aos-linux-arm64"
      sha256 "1701cbd41ac2334119328ba3b8c229638126eb3ba9e0f06a65267ea7036b7b25"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.967.0/aoscompose-linux-arm64"
        sha256 "1701cbd41ac2334119328ba3b8c229638126eb3ba9e0f06a65267ea7036b7b25"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.967.0/aosguard-linux-arm64"
        sha256 "dc09d481d706399f31d656dbb9cc20d1785d08f5d3165c61358d9d8615010f80"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.967.0/treehouse-linux-arm64"
        sha256 "7fb4ec504a18d930fb29f77768669bd7c21fead0e9822ac029bf42fbe8d01482"
      end
    end
  end

  def install
    bin.install Dir["aos-*"].first => "aos"
    resource("aoscompose").stage { bin.install Dir["aoscompose-*"].first => "aoscompose" }
    bin.install_symlink bin/"aoscompose" => "aoscomposed"
    resource("aosguard").stage { bin.install Dir["aosguard-*"].first => "aosguard" }
    # macOS installs the signed bundle, whole (:nounzip) because a stage would
    # step into it, and links bin/treehouse to its executable. See docs/aos-cli.md.
    if OS.mac?
      resource("treehouse").stage do
        system "tar", "-xzf", Dir["*.tar.gz"].first, "-C", prefix
      end
      bin.install_symlink prefix/"Treehouse.app/Contents/MacOS/treehouse"
    else
      resource("treehouse").stage { bin.install Dir["treehouse-*"].first => "treehouse" }
    end
    # aterm is the old name, kept for one release window (COI-3950).
    bin.install_symlink bin/"treehouse" => "aterm"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/aos version")
    assert_match version.to_s, shell_output("#{bin}/aoscompose version")
    assert_match version.to_s, shell_output("#{bin}/aoscomposed version")
    assert_match version.to_s, shell_output("#{bin}/aosguard --version")
    assert_match version.to_s, shell_output("#{bin}/treehouse --version")
    assert_match version.to_s, shell_output("#{bin}/aterm --version")
  end
end
