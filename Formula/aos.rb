class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.782.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.782.0/aos-darwin-arm64"
    sha256 "abcd97e994dcd513fc02e3455476e1f1f1e19d26ef66957e124817ffb01e20bd"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.782.0/aoscompose-darwin-arm64"
      sha256 "abcd97e994dcd513fc02e3455476e1f1f1e19d26ef66957e124817ffb01e20bd"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.782.0/aosguard-darwin-arm64"
      sha256 "c5acbbd9ddce45272e6c9afb68724e4df797312c3b30abbd9b3b15a1908e52c2"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.782.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "3e35af90d39e9d7de1afc67cbc9253f42ccf1e79242b45905f8ac375cfd62567"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.782.0/aos-linux-amd64"
      sha256 "d8c326afa2bc17ce6c4becfa68015b2f2860857bce905751ca6956f23104842f"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.782.0/aoscompose-linux-amd64"
        sha256 "d8c326afa2bc17ce6c4becfa68015b2f2860857bce905751ca6956f23104842f"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.782.0/aosguard-linux-amd64"
        sha256 "05d5797ffd126e8f758cd17f6326dd0a44c028ad75cb7aefe3940833753dfd14"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.782.0/treehouse-linux-amd64"
        sha256 "c16e883039aed70aae1f4b815955e63c999f59f6ef0c67780f29d8297b72d7ae"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.782.0/aos-linux-arm64"
      sha256 "4e484d7fb743fd3787aae2097bf86fe22c32a4789d7e5c119285e4f20c17f0fc"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.782.0/aoscompose-linux-arm64"
        sha256 "4e484d7fb743fd3787aae2097bf86fe22c32a4789d7e5c119285e4f20c17f0fc"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.782.0/aosguard-linux-arm64"
        sha256 "d2a9789fc91294eb8f98c8fe99ccf92787138b1e5cbe3ebd9ecd4bfd04833a83"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.782.0/treehouse-linux-arm64"
        sha256 "b34a07b5c4cd5671d753882b9495aa54e22d6633cdc6a29c50beff12af7402b9"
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
