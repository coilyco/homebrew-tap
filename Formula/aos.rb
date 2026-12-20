class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1037.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1037.0/aos-darwin-arm64"
    sha256 "72a754ff131acf41097101b03f46d505e01b934afe6294bf2dd2a42699c43f47"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1037.0/aoscompose-darwin-arm64"
      sha256 "72a754ff131acf41097101b03f46d505e01b934afe6294bf2dd2a42699c43f47"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1037.0/aosguard-darwin-arm64"
      sha256 "eea8ce70205b55c47667a4cf00318fe994397f566404310324129bc8b5a2d8ed"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1037.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "b6c49b6f0437c61813cc1ff36245b69cdb1da7f16904eefcc646cb81bfa9cafc"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1037.0/aos-linux-amd64"
      sha256 "5cbcfa558cfcaa41484e394ec51b16063bad34afeccf944725f64999ce461367"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1037.0/aoscompose-linux-amd64"
        sha256 "5cbcfa558cfcaa41484e394ec51b16063bad34afeccf944725f64999ce461367"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1037.0/aosguard-linux-amd64"
        sha256 "479c2ea69372c24ef8d837d35e42570b4b9681709f4ee96e4e2f8147ed3cea43"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1037.0/treehouse-linux-amd64"
        sha256 "9da12f9899629ec1609afa9fae2c7cb3eefbaf19aee3a51b0ab94700c25e9d6c"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1037.0/aos-linux-arm64"
      sha256 "2ef55361a41f613c38efec40e757b41dae03e44b36bd64a6d618fc3e0f80b438"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1037.0/aoscompose-linux-arm64"
        sha256 "2ef55361a41f613c38efec40e757b41dae03e44b36bd64a6d618fc3e0f80b438"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1037.0/aosguard-linux-arm64"
        sha256 "7bb68a8803895bc97c1e9254089e0b1aade0b0135761e53d852c5634cfc9ade1"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1037.0/treehouse-linux-arm64"
        sha256 "45343a4917a805eb4014de85f405c325ee35aab2f7e8cb571e022b58910d56b4"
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
