class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1211.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1211.0/aos-darwin-arm64"
    sha256 "84fc12ce344060231a4b632d49173da1a7ca20b8aa9af27070e48d618c623f59"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1211.0/aoscompose-darwin-arm64"
      sha256 "84fc12ce344060231a4b632d49173da1a7ca20b8aa9af27070e48d618c623f59"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1211.0/aosguard-darwin-arm64"
      sha256 "446873952d0d719f88ac9cdc4ea87537d2ce74d21dbe7fe689c4464bffe4c900"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1211.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "f467f0cf49265eb206deb9cb2bd441875af7aa1261dc972340f6e0f1f196187c"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1211.0/aos-linux-amd64"
      sha256 "967ba146bf90516dbb504449f1105b9e169839fdff16adf9b53d41586514817f"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1211.0/aoscompose-linux-amd64"
        sha256 "967ba146bf90516dbb504449f1105b9e169839fdff16adf9b53d41586514817f"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1211.0/aosguard-linux-amd64"
        sha256 "787b2daef2a849a0d4ea577678f818e9801a7f71a891a365051c751ceb4d9d6d"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1211.0/treehouse-linux-amd64"
        sha256 "bdb8b514f4cff58d258bb919093ca838e382f9253332d14c98f3831217695be4"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1211.0/aos-linux-arm64"
      sha256 "eb1a8b1300f47025b4d448755c97f9eb5ceb7233e45171bc149e51548b940855"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1211.0/aoscompose-linux-arm64"
        sha256 "eb1a8b1300f47025b4d448755c97f9eb5ceb7233e45171bc149e51548b940855"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1211.0/aosguard-linux-arm64"
        sha256 "c4e58030608b124d902aae952d966f278d850e4cf82aa5199d7c25f342529e79"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1211.0/treehouse-linux-arm64"
        sha256 "c982e35cc3e1d63a4c64dca1cc1948bbb206c818a4a7c61f7fa3f8ee8cb1909e"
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
