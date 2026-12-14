class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.904.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.904.0/aos-darwin-arm64"
    sha256 "999bf0ff23f162fa6f6cc9efad922ae9cd8f5cbec9c21424faa8b1fe65d1afb1"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.904.0/aoscompose-darwin-arm64"
      sha256 "999bf0ff23f162fa6f6cc9efad922ae9cd8f5cbec9c21424faa8b1fe65d1afb1"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.904.0/aosguard-darwin-arm64"
      sha256 "c4a8d6ab244de147dddf75eea9b0ba21e37de8d8beed4cc4b25abee65a432e69"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.904.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "3a22c6217e0b9d13826b7f1582a26e8c9ce59d69fd714439cc0359649b38a032"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.904.0/aos-linux-amd64"
      sha256 "4461a612b5cd4ed918d93ed7b87648ed65529559fe5a2bcfbf0d27a2962663d2"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.904.0/aoscompose-linux-amd64"
        sha256 "4461a612b5cd4ed918d93ed7b87648ed65529559fe5a2bcfbf0d27a2962663d2"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.904.0/aosguard-linux-amd64"
        sha256 "28d256c846c745ed90055e7fb616959487a023f86b948299eef58b78840a104a"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.904.0/treehouse-linux-amd64"
        sha256 "17a6c0a415704484aca446ff9ae52b555421c92a19d9beb6206c43459a85e65d"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.904.0/aos-linux-arm64"
      sha256 "9c7e6de06d14728695d86e0745e7373b10005ee8fb36a10e5d92f0f62730b46d"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.904.0/aoscompose-linux-arm64"
        sha256 "9c7e6de06d14728695d86e0745e7373b10005ee8fb36a10e5d92f0f62730b46d"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.904.0/aosguard-linux-arm64"
        sha256 "1c210f59ac8f10f9d283c2ec9b452636fed33673b68437ab7ccde0b4ddbb530a"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.904.0/treehouse-linux-arm64"
        sha256 "a62251dc8fa38636e0308a8b04b21f05eed92e027a33c0dec87af0f9151e059a"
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
