class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1007.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1007.0/aos-darwin-arm64"
    sha256 "196b198e5f2e785d381353f7942d9ee3ab095dccc49abc0fd6ef27234122566f"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1007.0/aoscompose-darwin-arm64"
      sha256 "196b198e5f2e785d381353f7942d9ee3ab095dccc49abc0fd6ef27234122566f"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1007.0/aosguard-darwin-arm64"
      sha256 "2eaaf516be492e980cfc42c3eb2fbfc03a979afadb824d379c5246265b9d15f8"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1007.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "bd93c373b3cbb4389ae173514798932b03e17292e337a194f33d5be23cfed8de"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1007.0/aos-linux-amd64"
      sha256 "50d267f5090f430711d6590c285f5ae4bed3ff6d17016b2ceae2a65de187af8b"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1007.0/aoscompose-linux-amd64"
        sha256 "50d267f5090f430711d6590c285f5ae4bed3ff6d17016b2ceae2a65de187af8b"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1007.0/aosguard-linux-amd64"
        sha256 "89d8f4b9b061f571556f803840e828ac4e7d39d4451e58ccc8df789094449093"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1007.0/treehouse-linux-amd64"
        sha256 "f44e6ecf7888010534bcae2afe980649f7d65a8658e937a5196e87a2fb418267"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1007.0/aos-linux-arm64"
      sha256 "6e6eccdc64cc5407b2403ea9b3cec4a5e04802ca52c1851e407fc98c58270a37"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1007.0/aoscompose-linux-arm64"
        sha256 "6e6eccdc64cc5407b2403ea9b3cec4a5e04802ca52c1851e407fc98c58270a37"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1007.0/aosguard-linux-arm64"
        sha256 "628f5ff43eccc38dab738100a33c289fa980d78ce73a86daa1d42a9c9e5400c5"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1007.0/treehouse-linux-arm64"
        sha256 "246e99d97f9667bdfc6769702d7b3ccb832aafd3abe73009ad44503e271ca3d1"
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
