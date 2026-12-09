class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.781.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.781.0/aos-darwin-arm64"
    sha256 "805d152f8a8f4f065f6b05e93c11eb4d1e97837906739c6aff4d7684c4b3003e"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.781.0/aoscompose-darwin-arm64"
      sha256 "805d152f8a8f4f065f6b05e93c11eb4d1e97837906739c6aff4d7684c4b3003e"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.781.0/aosguard-darwin-arm64"
      sha256 "e8e6c049afdfc4582eceba56d7439cb56e2f270cd2bd0ca467c2d2a72742e189"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.781.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "517f3738f6b6e1c4fe5c49d8ff810e328d2d0f7449af4538c9463938c684e789"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.781.0/aos-linux-amd64"
      sha256 "21a082a94ef914b30bae214f5c87b6c3c68213197f74f4eb6e7f32f20e5e7a1c"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.781.0/aoscompose-linux-amd64"
        sha256 "21a082a94ef914b30bae214f5c87b6c3c68213197f74f4eb6e7f32f20e5e7a1c"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.781.0/aosguard-linux-amd64"
        sha256 "f8c30f65bc5b4945ba4c201c88eaabec2e444221bafbf15f0c2a04ef3007b9cd"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.781.0/treehouse-linux-amd64"
        sha256 "945b31a692fa2b00ec5c8a8cf16a819bfc025cdcfe7ca623f726ef47da34a81c"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.781.0/aos-linux-arm64"
      sha256 "6a9b519296e829a0050d991f04c637a95420f2998046ca7c0ab75bee07461325"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.781.0/aoscompose-linux-arm64"
        sha256 "6a9b519296e829a0050d991f04c637a95420f2998046ca7c0ab75bee07461325"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.781.0/aosguard-linux-arm64"
        sha256 "e5f181a46bba4ccc326b2601a99de74bb46f015240ed9b3881845e0ce6d82c75"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.781.0/treehouse-linux-arm64"
        sha256 "d8f66fa1aabde002af661f240280753398597c9ac3c7197bb9c06baa9efcb2a7"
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
