class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1004.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1004.0/aos-darwin-arm64"
    sha256 "242cf34a881ba50a38b78252636e94433d2879c97e7731c90fa2f9761b0ec59e"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1004.0/aoscompose-darwin-arm64"
      sha256 "242cf34a881ba50a38b78252636e94433d2879c97e7731c90fa2f9761b0ec59e"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1004.0/aosguard-darwin-arm64"
      sha256 "45fc4e8f6114ce8314f53e0df60c410b92376923adc7c914015917fee5ddac3d"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1004.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "9faa37e239a67065699b75ebb8b124470df106b309e06870a980f9f74fa6c340"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1004.0/aos-linux-amd64"
      sha256 "ff7b849a6f8189e863dcba8da422d4b7ad5dde2d363eb90cd83d785393acaafe"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1004.0/aoscompose-linux-amd64"
        sha256 "ff7b849a6f8189e863dcba8da422d4b7ad5dde2d363eb90cd83d785393acaafe"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1004.0/aosguard-linux-amd64"
        sha256 "58a2303798ca84cf69a673a5c40c4ce2b403192c1f05cf9e4397b5fe71a5ded0"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1004.0/treehouse-linux-amd64"
        sha256 "1841ff3fa18887d95951ae2eaa23c2465fd385d8b4ccba9dc48d4b7e2ed024e7"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1004.0/aos-linux-arm64"
      sha256 "a5a737b7a812fe94a0c32561c8e5c2a3e69d2c50d20350c19468d3301a4559bf"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1004.0/aoscompose-linux-arm64"
        sha256 "a5a737b7a812fe94a0c32561c8e5c2a3e69d2c50d20350c19468d3301a4559bf"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1004.0/aosguard-linux-arm64"
        sha256 "9d6371255e5780469c173121cffaee03412c7eb0cb90eec73e6942128159cca5"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1004.0/treehouse-linux-arm64"
        sha256 "83c07e9fddfc39d37743f4d941782c810de95dbe7addfd458f477245c7d7353e"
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
