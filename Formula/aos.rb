class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.838.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.838.0/aos-darwin-arm64"
    sha256 "f1a1bb41ce40764d2dd441d69c5b76386c005634f2d50e85e8c1b0f28c38bb14"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.838.0/aoscompose-darwin-arm64"
      sha256 "f1a1bb41ce40764d2dd441d69c5b76386c005634f2d50e85e8c1b0f28c38bb14"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.838.0/aosguard-darwin-arm64"
      sha256 "b3f422735177979e87cc95f83d6a8b64e4e1536857f8b2268064fba19cad245a"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.838.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "168a704863e807fc1ca761d66e70177892ece9daf5f9fa5d7abb6c7588eb4c23"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.838.0/aos-linux-amd64"
      sha256 "e8042a97e2511fa80b2e55e42fd9b420ffc65f4024520fb307b47f2fde06cc0f"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.838.0/aoscompose-linux-amd64"
        sha256 "e8042a97e2511fa80b2e55e42fd9b420ffc65f4024520fb307b47f2fde06cc0f"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.838.0/aosguard-linux-amd64"
        sha256 "4479865742a39a4b02eb438068e64778691feb2ebe3b81eb2745b416f64fd2f6"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.838.0/treehouse-linux-amd64"
        sha256 "a888411ac4ec114e48e16241bf1485e284c224bdc038adca97589d54236fc968"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.838.0/aos-linux-arm64"
      sha256 "794b8ef4d81b7d673a26fea42d223c7be37b4ec366b92a41fd1a970a9ff25d36"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.838.0/aoscompose-linux-arm64"
        sha256 "794b8ef4d81b7d673a26fea42d223c7be37b4ec366b92a41fd1a970a9ff25d36"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.838.0/aosguard-linux-arm64"
        sha256 "d3ad0a89e322063f8277fca952aaad1a2a226a88d0aa40368a6b1efaf3191d92"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.838.0/treehouse-linux-arm64"
        sha256 "4f23041f69bb6ab464cfea660f981e0346a926949eb4f349f10af19c1a19095a"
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
