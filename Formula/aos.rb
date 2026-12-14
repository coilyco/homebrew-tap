class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.851.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.851.0/aos-darwin-arm64"
    sha256 "65fbe1c0b4bcbe210c173c7d1afb416b75b0311925452c0260cfb73d6a0ae8a2"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.851.0/aoscompose-darwin-arm64"
      sha256 "65fbe1c0b4bcbe210c173c7d1afb416b75b0311925452c0260cfb73d6a0ae8a2"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.851.0/aosguard-darwin-arm64"
      sha256 "4bbf8ee6cd756c07697e6c59c9b750747f39cea4c9ff8d24868478efe1861d90"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.851.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "f4d2c3cfca34bf50cb4a1b80b1739759d5d8f008860ea660c8f31d2fa3638dac"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.851.0/aos-linux-amd64"
      sha256 "e0813db38275b5ba3e6bab1a46a2a16eff46f7ab4db365ba59fb71d2259fe8a6"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.851.0/aoscompose-linux-amd64"
        sha256 "e0813db38275b5ba3e6bab1a46a2a16eff46f7ab4db365ba59fb71d2259fe8a6"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.851.0/aosguard-linux-amd64"
        sha256 "a67d1696fb2b84e175ca4d88db1c539b7a44309d5332eb15e467c5333757fe7f"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.851.0/treehouse-linux-amd64"
        sha256 "871199d54df1ab27a1c11e349b96b2fd8f86121a4cfccafd662f1fcdda72e1ac"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.851.0/aos-linux-arm64"
      sha256 "fe203852f89c9c2ad46a2d1d9c4e5e1b871e59c151f9dc7fc458d2aa71fe7f56"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.851.0/aoscompose-linux-arm64"
        sha256 "fe203852f89c9c2ad46a2d1d9c4e5e1b871e59c151f9dc7fc458d2aa71fe7f56"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.851.0/aosguard-linux-arm64"
        sha256 "bc8c731fc41acb01d60e5fc0b3dcf6a5470f472020ff692df33db3cd37031047"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.851.0/treehouse-linux-arm64"
        sha256 "1337bc8fad1e61021957b970ed3be1249caa1c40e8e22efa417fa2be74f7a94d"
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
