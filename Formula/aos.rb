class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1203.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1203.0/aos-darwin-arm64"
    sha256 "aa7c6110e906ffe08a614e2f20c4e752c502b89ebdcd21f112aa4b4ed46cbdfb"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1203.0/aoscompose-darwin-arm64"
      sha256 "aa7c6110e906ffe08a614e2f20c4e752c502b89ebdcd21f112aa4b4ed46cbdfb"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1203.0/aosguard-darwin-arm64"
      sha256 "28afa26c690bf2bce6f7acf8267d2dd5bf7637f5d255c021f36fa2dc7f06560c"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1203.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "99136f5accb7b76d53e8f3975bcad2e8b868b81119667f1dd2ef884fd072b4a2"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1203.0/aos-linux-amd64"
      sha256 "37623974af81ccdd5ff87e5f1809544270a924277bff1ef88817154e2c9d8b81"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1203.0/aoscompose-linux-amd64"
        sha256 "37623974af81ccdd5ff87e5f1809544270a924277bff1ef88817154e2c9d8b81"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1203.0/aosguard-linux-amd64"
        sha256 "0aa8586072cb8d500809f080d172b90eff77cb0ff191b68477fb043839c64eaf"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1203.0/treehouse-linux-amd64"
        sha256 "4311c8543188762c4b4f747e391921d17820a8ead71e6b58e73cc4363da7bbe2"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1203.0/aos-linux-arm64"
      sha256 "6df9dc0dcba1b136c69c0166e6d7a7fd40277f565f5667e3db3ca6422a2002f2"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1203.0/aoscompose-linux-arm64"
        sha256 "6df9dc0dcba1b136c69c0166e6d7a7fd40277f565f5667e3db3ca6422a2002f2"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1203.0/aosguard-linux-arm64"
        sha256 "09712540096625a4d1f27cbce01783a67ff9cd0f6f0d85fa445fbc4a08ac7e18"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1203.0/treehouse-linux-arm64"
        sha256 "846700895610fde3ab24dc62ec1f05407f153bc5b53a7aa66df7c42ef93376b7"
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
    # treectl is the command. treehouse and aterm are its aliases (COI-3338).
    bin.install_symlink bin/"treehouse" => "treectl"
    bin.install_symlink bin/"treehouse" => "aterm"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/aos version")
    assert_match version.to_s, shell_output("#{bin}/aoscompose version")
    assert_match version.to_s, shell_output("#{bin}/aoscomposed version")
    assert_match version.to_s, shell_output("#{bin}/aosguard --version")
    assert_match version.to_s, shell_output("#{bin}/treectl --version")
    assert_match version.to_s, shell_output("#{bin}/treehouse --version")
    assert_match version.to_s, shell_output("#{bin}/aterm --version")
  end
end
