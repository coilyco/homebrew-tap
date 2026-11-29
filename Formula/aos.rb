class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.700.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.700.0/aos-darwin-arm64"
    sha256 "e483e1366c88e0d8059be6f4d2dde47c87597634c4d53de832c522f508aebe25"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.700.0/aoscompose-darwin-arm64"
      sha256 "e483e1366c88e0d8059be6f4d2dde47c87597634c4d53de832c522f508aebe25"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.700.0/aosguard-darwin-arm64"
      sha256 "000dbaf221d82606993dd5bd1231eca55caef7073858134dccb9d9b30ad873d8"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.700.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "f295921ff0a18facd459e4078264dca1edb2b9efb0ec71af22a776b49732753d"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.700.0/aos-linux-amd64"
      sha256 "ad802e1a52ba7af6236ac32ee332baa0dfb913c3feeecc496cd2fe233b9d3c12"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.700.0/aoscompose-linux-amd64"
        sha256 "ad802e1a52ba7af6236ac32ee332baa0dfb913c3feeecc496cd2fe233b9d3c12"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.700.0/aosguard-linux-amd64"
        sha256 "5ae4a5b2d72b739d0b28a3b5ec4093275042d9a158b8473692e274e618fa7036"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.700.0/treehouse-linux-amd64"
        sha256 "d7bcd78e7485899e7c095cb57649022afceff21d7a751ffa1994ab379a323d36"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.700.0/aos-linux-arm64"
      sha256 "347437262653c6048a5471fc6b5f513583d91eb22307dfa136cbdfdd0d06af17"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.700.0/aoscompose-linux-arm64"
        sha256 "347437262653c6048a5471fc6b5f513583d91eb22307dfa136cbdfdd0d06af17"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.700.0/aosguard-linux-arm64"
        sha256 "73b55a5ca3c5837f59de3e5300b34b3eb1127c0136dadf0c3b5eda5533f5711d"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.700.0/treehouse-linux-arm64"
        sha256 "9f180e961ee9a16553928c18289cf0bc1a12c8336187ac3ff26eac46b641f2ed"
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
