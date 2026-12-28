class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1126.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1126.0/aos-darwin-arm64"
    sha256 "c5935c12084aea11fb4d37a74755607af6c833b57c8c816e85451bf6460af8f3"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1126.0/aoscompose-darwin-arm64"
      sha256 "c5935c12084aea11fb4d37a74755607af6c833b57c8c816e85451bf6460af8f3"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1126.0/aosguard-darwin-arm64"
      sha256 "29dbe325fa73716b4c1aee7524ae1c6bccf4d1ed2cca00b04064b6bb43420bdd"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1126.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "3a5c026b4007ba7b6004bcc585086f06b4e655f52ad9de5231babb814783e290"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1126.0/aos-linux-amd64"
      sha256 "7b7fbccf7ac10fcebefa38d0cfa41d5c7802c338e8132eee8bf40d5e0c5305ca"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1126.0/aoscompose-linux-amd64"
        sha256 "7b7fbccf7ac10fcebefa38d0cfa41d5c7802c338e8132eee8bf40d5e0c5305ca"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1126.0/aosguard-linux-amd64"
        sha256 "56f032fe23741b72cf5ab193a2fa0015590292834d37d9086298b99bc145e9d6"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1126.0/treehouse-linux-amd64"
        sha256 "18ff0ac09d2f19c91b90bdfb1930b2ecfe23e10d5f05889744bcca58208b9deb"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1126.0/aos-linux-arm64"
      sha256 "a17e1b90aa25c06d96931d15f5ae142d6b2ddb85d7c68768fc9c08e52bb55035"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1126.0/aoscompose-linux-arm64"
        sha256 "a17e1b90aa25c06d96931d15f5ae142d6b2ddb85d7c68768fc9c08e52bb55035"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1126.0/aosguard-linux-arm64"
        sha256 "ad08f1aed5bd3912c2ecb86ac6ed6f4a1a4ace89e1b25a1574af6d5d506975a2"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1126.0/treehouse-linux-arm64"
        sha256 "ce3c48d5d151d5028b1295aac8dd653724a2679b1f194d5b2446e9fd3069bd59"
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
