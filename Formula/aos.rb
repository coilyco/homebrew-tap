class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1078.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1078.0/aos-darwin-arm64"
    sha256 "dbdabdb5c66029f1ed34881e1e730099a5104efa9b4c887f5ba3b761b5cf8dd3"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1078.0/aoscompose-darwin-arm64"
      sha256 "dbdabdb5c66029f1ed34881e1e730099a5104efa9b4c887f5ba3b761b5cf8dd3"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1078.0/aosguard-darwin-arm64"
      sha256 "7d2300b33d0d05053dbc4dbbf84590af974b430a558775ac17a8404f249f222c"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1078.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "7e5353d4b78a0de5e458b910d34d0095a0c545b4bb6b35058296698c1d30586f"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1078.0/aos-linux-amd64"
      sha256 "3b6aa10ae87890f975e45195b46c45bff1d0070d5cf3a04443f6da98d03f7b04"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1078.0/aoscompose-linux-amd64"
        sha256 "3b6aa10ae87890f975e45195b46c45bff1d0070d5cf3a04443f6da98d03f7b04"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1078.0/aosguard-linux-amd64"
        sha256 "ade8fada55ffe707e794b502d1d01df587fcf193d78d3323cf1bd6601ae337ba"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1078.0/treehouse-linux-amd64"
        sha256 "5460efedf78b8928d457e6e94410ecd9c42d0997a1b2a2c45cb8e97403c626de"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1078.0/aos-linux-arm64"
      sha256 "1285da44ed61d4cb8389efa981e6abc2054bb36d48e89ce2476498d06a2d007e"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1078.0/aoscompose-linux-arm64"
        sha256 "1285da44ed61d4cb8389efa981e6abc2054bb36d48e89ce2476498d06a2d007e"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1078.0/aosguard-linux-arm64"
        sha256 "724e1710db9edc7a2997373df0c08051c76bc636f0005538cb72986a83b2e78d"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1078.0/treehouse-linux-arm64"
        sha256 "57086660daad3b1f9d5c870bd84cd1b311bae9b42f0bab57aa1ca8b1f7595f66"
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
