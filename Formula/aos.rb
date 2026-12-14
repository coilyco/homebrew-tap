class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.866.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.866.0/aos-darwin-arm64"
    sha256 "af257b873c8151175416d834800a8967d51a8d0b98662b72a951838912589581"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.866.0/aoscompose-darwin-arm64"
      sha256 "af257b873c8151175416d834800a8967d51a8d0b98662b72a951838912589581"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.866.0/aosguard-darwin-arm64"
      sha256 "ffe615cb99fcf544aa3331386075527e8cead6d06bd9a1970bc19c69fbf65ed0"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.866.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "016347f7d1aa24f777ea9e0fe526f2b684255209d224dc0621be388839675b90"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.866.0/aos-linux-amd64"
      sha256 "c150538917078186b628cd528ec349cbc33fcc19ae7a6ecc17ad8198d61396ff"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.866.0/aoscompose-linux-amd64"
        sha256 "c150538917078186b628cd528ec349cbc33fcc19ae7a6ecc17ad8198d61396ff"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.866.0/aosguard-linux-amd64"
        sha256 "56124599e95ead63c851db3ff58d6dacb08d64768d91df4d991e6a3b9a70f079"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.866.0/treehouse-linux-amd64"
        sha256 "951eb31798857d659c859b64640c546331dcbead81057ad3c917c6dc47b06960"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.866.0/aos-linux-arm64"
      sha256 "1cdd37ac3a0638955f623d1f4b388f19a62642447d090eded73d7ff82e345854"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.866.0/aoscompose-linux-arm64"
        sha256 "1cdd37ac3a0638955f623d1f4b388f19a62642447d090eded73d7ff82e345854"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.866.0/aosguard-linux-arm64"
        sha256 "8e4dc69f2e408d819b1ce5202d338c99bdfad30e1dd3632bcb25f915f4279461"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.866.0/treehouse-linux-arm64"
        sha256 "021a6f8d5ba7a35ade286b44d3002c05859a43e9da10fbaf019976c0067a8d76"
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
