class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1205.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1205.0/aos-darwin-arm64"
    sha256 "0914c38a417953666db32226a7f0fc9cb6e681304192c9ff871837843213ad72"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1205.0/aoscompose-darwin-arm64"
      sha256 "0914c38a417953666db32226a7f0fc9cb6e681304192c9ff871837843213ad72"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1205.0/aosguard-darwin-arm64"
      sha256 "c7bdbf701e45c370533d3dc232b09b3d8fd0354632d750ff58b6704bda1262d9"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1205.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "c00e30eb229ebc36871c273b58fc504311bc193df3a5afbfbc5cf2cf304eeb24"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1205.0/aos-linux-amd64"
      sha256 "90b59c826c746bfa9aa45fe990bcdf76cb5dc681418804ea3d296b97eabdf837"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1205.0/aoscompose-linux-amd64"
        sha256 "90b59c826c746bfa9aa45fe990bcdf76cb5dc681418804ea3d296b97eabdf837"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1205.0/aosguard-linux-amd64"
        sha256 "0ec3db2b8869f5a5c7b605de9e027ecd7c12063c4d527dd5ac07fc52cc5c0a16"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1205.0/treehouse-linux-amd64"
        sha256 "e927d4c661d2fd4c9cd8973736cb74291fdb3dc9d0433da61022e1777fb5d447"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1205.0/aos-linux-arm64"
      sha256 "45447fc5e869a374090437f6a9abfb70b8338c934b3a1e21cae84b6ac5db08ec"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1205.0/aoscompose-linux-arm64"
        sha256 "45447fc5e869a374090437f6a9abfb70b8338c934b3a1e21cae84b6ac5db08ec"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1205.0/aosguard-linux-arm64"
        sha256 "6c8f5b7dc160710c49184d502db89fa0467d53ff06c95e080b3640dd7b91c9ff"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1205.0/treehouse-linux-arm64"
        sha256 "663aae6bf25a75be006e1e3719c04de35c2247d5640bf82039ee0e21be38ade4"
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
