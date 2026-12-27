class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1094.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1094.0/aos-darwin-arm64"
    sha256 "7caa81bd1e9d347eea46809a4b6b575b7b4b247bb12f99053fc682b6c7273482"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1094.0/aoscompose-darwin-arm64"
      sha256 "7caa81bd1e9d347eea46809a4b6b575b7b4b247bb12f99053fc682b6c7273482"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1094.0/aosguard-darwin-arm64"
      sha256 "e724e24ef628b3cb4a0728f06a6e474fa8d37e86ef518dd583ae4c82422a7a17"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1094.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "52dfa5b51b5b48ddb14ce5a794a17636de6ee69cc2be3995eb635c7509ab40d7"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1094.0/aos-linux-amd64"
      sha256 "51c1de2924cbf3324b2b9d24cbe39079507cdf894839f345aa9dcd2e2285c4cc"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1094.0/aoscompose-linux-amd64"
        sha256 "51c1de2924cbf3324b2b9d24cbe39079507cdf894839f345aa9dcd2e2285c4cc"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1094.0/aosguard-linux-amd64"
        sha256 "8b28ef799616adf674f9dfaf071a6398fcc107d1fc3e17d006639b7910599cd5"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1094.0/treehouse-linux-amd64"
        sha256 "4d3d1b88eaff0d0bd73699bc89217b8122b9339e02327a4e37f94da0428503ee"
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
