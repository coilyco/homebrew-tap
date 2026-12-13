class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.824.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.824.0/aos-darwin-arm64"
    sha256 "017c555623de3a82650bb8c0aa2c4a8bf71707b4d3ff9d5d01471a65ab49682e"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.824.0/aoscompose-darwin-arm64"
      sha256 "017c555623de3a82650bb8c0aa2c4a8bf71707b4d3ff9d5d01471a65ab49682e"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.824.0/aosguard-darwin-arm64"
      sha256 "034aa96c89289502483738a10b995253d0060480e17dfccc6a52c55eae6e2821"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.824.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "521f6dc34144d47ce4eb8963eae137c34c8cecc8ddf86323493e2e95f6b9dd46"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.824.0/aos-linux-amd64"
      sha256 "17dc035983bfef76edb984c37e302b8b4bf1f131ede70354bcf2d8d639b4b44a"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.824.0/aoscompose-linux-amd64"
        sha256 "17dc035983bfef76edb984c37e302b8b4bf1f131ede70354bcf2d8d639b4b44a"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.824.0/aosguard-linux-amd64"
        sha256 "6023d40d64db63f871c7bf8695ac1fc07fff71520665ac526a82a6c9c54aa780"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.824.0/treehouse-linux-amd64"
        sha256 "6a17330f5f723f2c3decc58ac40aa45eb753d7d5a6fd35171634768b8588acac"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.824.0/aos-linux-arm64"
      sha256 "9229427e740a8ccaa2ad50ae82a9f8ee9c96b7edf9d7830faab10983b6978de9"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.824.0/aoscompose-linux-arm64"
        sha256 "9229427e740a8ccaa2ad50ae82a9f8ee9c96b7edf9d7830faab10983b6978de9"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.824.0/aosguard-linux-arm64"
        sha256 "cf247c1cda5293556dc558d3a69efa1833f974197acfca9e4042e312d0c5a1e2"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.824.0/treehouse-linux-arm64"
        sha256 "7b045a371e412a1b6a5427169c291eecd4ab9cf00b9f12ef60622afec7a96046"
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
