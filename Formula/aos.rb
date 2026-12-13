class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.839.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.839.0/aos-darwin-arm64"
    sha256 "04b5069999bd260372be22037e1c83fb7107e82d7c0f2e9f33ef2c5b3392e676"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.839.0/aoscompose-darwin-arm64"
      sha256 "04b5069999bd260372be22037e1c83fb7107e82d7c0f2e9f33ef2c5b3392e676"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.839.0/aosguard-darwin-arm64"
      sha256 "6d80b5353ecefd52c1ff8ae9c8a810bca8d1052d312c8e8724383cf8f4404052"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.839.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "48013efbd5b0538d715113d883666e0bd17d2fba5512e0fa5c003236fa419afa"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.839.0/aos-linux-amd64"
      sha256 "5a243a0c76b8f8acae3c8fb415ef6fadd389cfd19494ac53c7f079fcfeb04f7e"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.839.0/aoscompose-linux-amd64"
        sha256 "5a243a0c76b8f8acae3c8fb415ef6fadd389cfd19494ac53c7f079fcfeb04f7e"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.839.0/aosguard-linux-amd64"
        sha256 "92ec06ebb682ee7285f3ec07ede133608c2cc76e7ea56454c9755a36ff5fbd42"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.839.0/treehouse-linux-amd64"
        sha256 "8de532c87708b2b42b39a51c16b8a0a13468e6d3f142205de6b230df3a08cbdf"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.839.0/aos-linux-arm64"
      sha256 "bfe0bbeac034554b700391dd2cba6d70dfebbbf327c0a488834d46ea625a0ed9"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.839.0/aoscompose-linux-arm64"
        sha256 "bfe0bbeac034554b700391dd2cba6d70dfebbbf327c0a488834d46ea625a0ed9"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.839.0/aosguard-linux-arm64"
        sha256 "ff44adef2b21c44517eafc9cd28b634ad42530c7df66817fac9adfc180944416"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.839.0/treehouse-linux-arm64"
        sha256 "cd403e3a9cc0f7bd640ce45d079f4f973ab7d80019f3274598fd88e88ad5cf71"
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
