class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1035.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1035.0/aos-darwin-arm64"
    sha256 "044991bfc5beab86c99983a4da030a0791f432407cb1d38d8b43ce94c8d1ee2a"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1035.0/aoscompose-darwin-arm64"
      sha256 "044991bfc5beab86c99983a4da030a0791f432407cb1d38d8b43ce94c8d1ee2a"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1035.0/aosguard-darwin-arm64"
      sha256 "0e3685313b0e2fda6679f67061fe805ec6ff6c81aaa2ff24645ce478e4961327"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1035.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "3450614ff962c23350bd311d7f26428be9994c5862f2adb971095b45b5338cf6"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1035.0/aos-linux-amd64"
      sha256 "75a9cad545ca9d62ca475d39ffb3a66dd52a9e40c8b8e08873df117596f2e94e"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1035.0/aoscompose-linux-amd64"
        sha256 "75a9cad545ca9d62ca475d39ffb3a66dd52a9e40c8b8e08873df117596f2e94e"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1035.0/aosguard-linux-amd64"
        sha256 "e4c7f291c40c57bbd6dd1ef4a91dbb1cbebe035938a18f7911f58fc467cef444"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1035.0/treehouse-linux-amd64"
        sha256 "ddbbf6969d931248517a62d755d131a048756968a9d9977d3195ce38b72dbae5"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1035.0/aos-linux-arm64"
      sha256 "e204ec9377153325c709f82f61ce26465320f9e7539370323181e929c1c50e87"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1035.0/aoscompose-linux-arm64"
        sha256 "e204ec9377153325c709f82f61ce26465320f9e7539370323181e929c1c50e87"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1035.0/aosguard-linux-arm64"
        sha256 "8768348164e1b0b259a3cb992609fabc0b7523ea7ff5e3e7abe83a338de42b4f"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1035.0/treehouse-linux-arm64"
        sha256 "e6b69c81cbd13b2891217ef2074e2600f02a2c66e0db3221573d2c2034810a8b"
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
