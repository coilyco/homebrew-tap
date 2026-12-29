class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1160.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1160.0/aos-darwin-arm64"
    sha256 "0944137d825496a76cc35820306ccf2a2af78f82a77ef45d6ba6005395251364"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1160.0/aoscompose-darwin-arm64"
      sha256 "0944137d825496a76cc35820306ccf2a2af78f82a77ef45d6ba6005395251364"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1160.0/aosguard-darwin-arm64"
      sha256 "bc71ec318243dfb85c0e9180c369d84d394077f4b5935972739d6b05b16c93a0"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1160.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "2f5b1a106b288ff9dde8fb8151adeba89970477a1d2136774226129451f66f2c"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1160.0/aos-linux-amd64"
      sha256 "6a4aed339189098e65f3906b0493a03177e242954fb2ca572fbfe3bf3e1430b5"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1160.0/aoscompose-linux-amd64"
        sha256 "6a4aed339189098e65f3906b0493a03177e242954fb2ca572fbfe3bf3e1430b5"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1160.0/aosguard-linux-amd64"
        sha256 "3659f3d5c6bb02add444f392132dc5aa26218b8c2bd1acbe4d012d7d509d2d70"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1160.0/treehouse-linux-amd64"
        sha256 "3622e20b5c3d64c65ed9369bd76b35b6b111ba8ab0d7c2b8ef79a7db22c6da77"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1160.0/aos-linux-arm64"
      sha256 "a18b3f1c8b723de393a9600c7d607d1b7484c0b80121a800d98be1b1901ea917"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1160.0/aoscompose-linux-arm64"
        sha256 "a18b3f1c8b723de393a9600c7d607d1b7484c0b80121a800d98be1b1901ea917"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1160.0/aosguard-linux-arm64"
        sha256 "b7a0a77c68c81b3dae440006273092af4f3312dc640c9714d045612e37d0ef51"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1160.0/treehouse-linux-arm64"
        sha256 "cc0855e92b431b279ed8c480b8de63ba5496333989f1d425c8bd19b2a6e1c8a4"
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
