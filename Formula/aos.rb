class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.741.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.741.0/aos-darwin-arm64"
    sha256 "19cf66661f63d476348a65428dc43592f3511c87f253e233f4f0d9e553a69cf0"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.741.0/aoscompose-darwin-arm64"
      sha256 "19cf66661f63d476348a65428dc43592f3511c87f253e233f4f0d9e553a69cf0"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.741.0/aosguard-darwin-arm64"
      sha256 "2b8f35a0bca100b97b9625556c97486814912f610dcf1821356baf16ff69eace"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.741.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "461d64bc394c45fe3215062c216a4cd82d861818ac83266841e79c2a9b63bc5b"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.741.0/aos-linux-amd64"
      sha256 "db9c55ce0ee70934bb23900d73947b45a4f39da07bd60a3ba189288a8b5c3457"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.741.0/aoscompose-linux-amd64"
        sha256 "db9c55ce0ee70934bb23900d73947b45a4f39da07bd60a3ba189288a8b5c3457"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.741.0/aosguard-linux-amd64"
        sha256 "306f7ff15ccecf6cc4093c60edcd8ce6f82e67303c0489cde0529d084a3937ef"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.741.0/treehouse-linux-amd64"
        sha256 "0f557b83d2bf50ea79a7c4f5f097369621d1591c4a2cfcfcddb1d27258b642a7"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.741.0/aos-linux-arm64"
      sha256 "a05f5264a576924beb25ed39f3709b34a96cbc1a01b63e3370698a4a2253bed7"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.741.0/aoscompose-linux-arm64"
        sha256 "a05f5264a576924beb25ed39f3709b34a96cbc1a01b63e3370698a4a2253bed7"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.741.0/aosguard-linux-arm64"
        sha256 "7017e02a6df6d4216493d166c0ae52cb457eebf00054aaf6b491aca7290b0549"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.741.0/treehouse-linux-arm64"
        sha256 "3c8c5e4c0f10b4b05d4538d5046a1d540984c3261cf0ff9d4d0fda5e01c81c4a"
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
