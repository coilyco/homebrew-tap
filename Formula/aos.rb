class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.720.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.720.0/aos-darwin-arm64"
    sha256 "644930637ef7a8e968b59b42836553ee1865cbb934a73380de3166be67c4b793"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.720.0/aoscompose-darwin-arm64"
      sha256 "644930637ef7a8e968b59b42836553ee1865cbb934a73380de3166be67c4b793"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.720.0/aosguard-darwin-arm64"
      sha256 "926b574fb027a3485c3a507ddc75db9e9c78585b7117d178c5dd67a437ca97ed"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.720.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "5575fd1a0533f083362a05b97db259f1c5b2254cdc90819dd85af8510d9ac901"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.720.0/aos-linux-amd64"
      sha256 "1b4444968400e71f4746b1aaed977c82cc113e83f7fead5909b3a4b8e8d1265b"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.720.0/aoscompose-linux-amd64"
        sha256 "1b4444968400e71f4746b1aaed977c82cc113e83f7fead5909b3a4b8e8d1265b"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.720.0/aosguard-linux-amd64"
        sha256 "f9578325a9a38fa28067c741ff2eb00aeece6fd4dc5fa77047bae62e01f1cb94"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.720.0/treehouse-linux-amd64"
        sha256 "2549a6046ae2be8762b77ea16f74532cde143cec0aeec96f22239c21bfc2c5a8"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.720.0/aos-linux-arm64"
      sha256 "7a44d7f195799e11b8f09da303f303c6707bee46b3cd96c73169cf9ee056f9ae"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.720.0/aoscompose-linux-arm64"
        sha256 "7a44d7f195799e11b8f09da303f303c6707bee46b3cd96c73169cf9ee056f9ae"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.720.0/aosguard-linux-arm64"
        sha256 "28e0a86a9068862a8e321fcda89a2de453bfc9b58214fbda149598bd72d4556d"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.720.0/treehouse-linux-arm64"
        sha256 "9c175016e4be9c4060aac7d2ff82797cbbe91d3227b33fe9eb28785341d0535a"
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
