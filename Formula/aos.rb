class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.955.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.955.0/aos-darwin-arm64"
    sha256 "42a5f8fc9831a82a4f0f906a1469cc2e3f8411d7229f012625599aa91d125811"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.955.0/aoscompose-darwin-arm64"
      sha256 "42a5f8fc9831a82a4f0f906a1469cc2e3f8411d7229f012625599aa91d125811"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.955.0/aosguard-darwin-arm64"
      sha256 "e32e8d30522af8d9f111b4643ba2fb6c8d6a3e6a176863133892ca37e9cd3c7d"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.955.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "0f1da61c70d403e15dca53394a14e2777b657af0973cea43c2d5c4bd9bcab543"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.955.0/aos-linux-amd64"
      sha256 "f703fb3798370ef8f0bdd39c8e1f5b6a23cab11aed4481ac60cc9fa2893f8d2e"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.955.0/aoscompose-linux-amd64"
        sha256 "f703fb3798370ef8f0bdd39c8e1f5b6a23cab11aed4481ac60cc9fa2893f8d2e"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.955.0/aosguard-linux-amd64"
        sha256 "cfddef3c19d2f85aa7fa4b5eef8b09057817ccbad1e5bd47298b6c6298978923"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.955.0/treehouse-linux-amd64"
        sha256 "36c00bdef7a15fbd4770719b24b37b7b213be41ef1b2898fc115e63ca261035e"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.955.0/aos-linux-arm64"
      sha256 "ac494762918763830149c2f7a14ff5967892b8d843efb8c364fca7df7f43bb37"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.955.0/aoscompose-linux-arm64"
        sha256 "ac494762918763830149c2f7a14ff5967892b8d843efb8c364fca7df7f43bb37"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.955.0/aosguard-linux-arm64"
        sha256 "698e88867da5da02b90ad3ead1ebf0c48a2f6041c5050986acb452d91d17b896"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.955.0/treehouse-linux-arm64"
        sha256 "f822456594f21b98290e06240bc176b9ce88f7fdc6d9d0d7118ac39a63c3c305"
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
