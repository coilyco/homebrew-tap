class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1014.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1014.0/aos-darwin-arm64"
    sha256 "7a575f4e23c26890fd9d51a011924bfe7f73c44a0313057522a6dc42f96f0e36"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1014.0/aoscompose-darwin-arm64"
      sha256 "7a575f4e23c26890fd9d51a011924bfe7f73c44a0313057522a6dc42f96f0e36"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1014.0/aosguard-darwin-arm64"
      sha256 "c8c78c227e4a8a7e5d5485113c31b178276f32dd83a7992a5ece97155eda6aa3"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1014.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "82accdeaf6643c7406add7779400323c921b511a0f625e8fb8af5886fd2db134"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1014.0/aos-linux-amd64"
      sha256 "86f21ddd9ae3c165cd60a4d5a841aa7c2f19932bf10efd84c9565d6dd94654fe"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1014.0/aoscompose-linux-amd64"
        sha256 "86f21ddd9ae3c165cd60a4d5a841aa7c2f19932bf10efd84c9565d6dd94654fe"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1014.0/aosguard-linux-amd64"
        sha256 "071ecebe0f4726b450c229058adddac24c97608cc40844ff55df746870756c48"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1014.0/treehouse-linux-amd64"
        sha256 "1c4c7014e67d66b21e401f4c5bfbce504a0d310b64d492748446cf5501bb47aa"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1014.0/aos-linux-arm64"
      sha256 "76672a81c6ffa9dae92ad33f8b292078c808e3dcaed368a8eaaa8fa0e06e09bc"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1014.0/aoscompose-linux-arm64"
        sha256 "76672a81c6ffa9dae92ad33f8b292078c808e3dcaed368a8eaaa8fa0e06e09bc"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1014.0/aosguard-linux-arm64"
        sha256 "77abf2877e9f7ac5ce830816630b290a397fad8f326dccfabcf42ca4e03c496c"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1014.0/treehouse-linux-arm64"
        sha256 "d2e788c22ef27803d44c3c59b907a7860b87b3ab9e767e8fd7c05a92a97a1553"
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
