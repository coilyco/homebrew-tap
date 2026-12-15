class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.939.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.939.0/aos-darwin-arm64"
    sha256 "3ae23120b9044038fed63ecb4569504ce2564a71973b52e00275cdc27f9513fc"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.939.0/aoscompose-darwin-arm64"
      sha256 "3ae23120b9044038fed63ecb4569504ce2564a71973b52e00275cdc27f9513fc"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.939.0/aosguard-darwin-arm64"
      sha256 "33b61e0790ed1889e1f329a9d45c56ccd75bb70c52ec3aaac714d903cfd84ba9"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.939.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "001143f0b4a783f5fd8de2830277a44a8b1bd8b31210c17d32dca5e0b5a0d74d"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.939.0/aos-linux-amd64"
      sha256 "10041227ce6a100d9ba10244fe6fc5774a1a49b602cbecb0df24f9a939e2bcbe"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.939.0/aoscompose-linux-amd64"
        sha256 "10041227ce6a100d9ba10244fe6fc5774a1a49b602cbecb0df24f9a939e2bcbe"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.939.0/aosguard-linux-amd64"
        sha256 "8cc3b250932a1e52d127cda6c7d540f498ec5e9ef2e5b8f05d6d7e5750f5156c"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.939.0/treehouse-linux-amd64"
        sha256 "27222b9ff6e0ab156f63101e64693a2d37ab945a1274052747cbb828908befb1"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.939.0/aos-linux-arm64"
      sha256 "1176d19f86dbf2a8bf1292fa9c545fb5f4f52b680db1c669ca5de3e9b472f477"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.939.0/aoscompose-linux-arm64"
        sha256 "1176d19f86dbf2a8bf1292fa9c545fb5f4f52b680db1c669ca5de3e9b472f477"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.939.0/aosguard-linux-arm64"
        sha256 "fb269ec5fde47d880ae6c65f68e0798e2e8f62671cefe1b4bf9cafc82a7c5971"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.939.0/treehouse-linux-arm64"
        sha256 "1ee076c752832a4cd37e858a91867b25dd5ca807d15e89f2b3e8f755fdf906c7"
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
