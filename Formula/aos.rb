class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.813.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.813.0/aos-darwin-arm64"
    sha256 "1e70853e95ec036b0b2304c1e22d220ce93110a30a2767c37b9d148d23e28572"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.813.0/aoscompose-darwin-arm64"
      sha256 "1e70853e95ec036b0b2304c1e22d220ce93110a30a2767c37b9d148d23e28572"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.813.0/aosguard-darwin-arm64"
      sha256 "4b5fcdb2991703edb475bfd0a3d94436d7f0751a8afb9ba37e6c847c893fbe89"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.813.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "c91edc195ddbc30b92b72b2f7aea1d6ad2ea04b5b223b0f4a1352dcf85aa2465"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.813.0/aos-linux-amd64"
      sha256 "9d5fa045e0a47fe7df814b70bdc919f761e96f92b3762f866872637ca401e55d"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.813.0/aoscompose-linux-amd64"
        sha256 "9d5fa045e0a47fe7df814b70bdc919f761e96f92b3762f866872637ca401e55d"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.813.0/aosguard-linux-amd64"
        sha256 "814fa67767068c4f6f408e8fa88de765d669b7d8a5babbf42fcf8ce1b3b24e42"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.813.0/treehouse-linux-amd64"
        sha256 "546e332744c020ba6bdb79d0ce37a27fbfa4a26538adc0505a756376d27d7000"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.813.0/aos-linux-arm64"
      sha256 "b5b24252b3160bbb92cb4195e5454a7732bea33423409794a272c277a95f3b78"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.813.0/aoscompose-linux-arm64"
        sha256 "b5b24252b3160bbb92cb4195e5454a7732bea33423409794a272c277a95f3b78"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.813.0/aosguard-linux-arm64"
        sha256 "4a7677afe7233aba06be5665b30493dcea81f7219bcbac84500f9c8c1c603d25"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.813.0/treehouse-linux-arm64"
        sha256 "86adf54eb5e2d339911c75dee91fdf011a60547c5e78d3b9ec232720124ceb28"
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
