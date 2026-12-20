class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.992.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.992.0/aos-darwin-arm64"
    sha256 "f40451cdbc5aad835d21aa4c1bae334cd024224fe4c9e0369f76b69328b61062"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.992.0/aoscompose-darwin-arm64"
      sha256 "f40451cdbc5aad835d21aa4c1bae334cd024224fe4c9e0369f76b69328b61062"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.992.0/aosguard-darwin-arm64"
      sha256 "a69dd198ed600f33612ab9519d07b0f148e57fbc952375f651983246f1f1232b"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.992.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "a3aa45014c407739b3146341c5c5b4dc3ffc348cda109c3e89fa2807ac90cb47"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.992.0/aos-linux-amd64"
      sha256 "766801393fb77bfe04bfd7a889f0fb642fbd931edd422ef7ae7a0962d3212ce0"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.992.0/aoscompose-linux-amd64"
        sha256 "766801393fb77bfe04bfd7a889f0fb642fbd931edd422ef7ae7a0962d3212ce0"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.992.0/aosguard-linux-amd64"
        sha256 "616a16ab20b8afa8d8e7c2a4eae5f32ebf51cc84733cc537d1c17d6db44e99d5"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.992.0/treehouse-linux-amd64"
        sha256 "91adf694e27a2d41313dfe11884670ef33783166832a969619d51e6894478760"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.992.0/aos-linux-arm64"
      sha256 "365fc18de996aa6f4a434afa31dd12639e62963dd5b077b5362fea2ee0d8370b"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.992.0/aoscompose-linux-arm64"
        sha256 "365fc18de996aa6f4a434afa31dd12639e62963dd5b077b5362fea2ee0d8370b"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.992.0/aosguard-linux-arm64"
        sha256 "1d87067ab6d23d0abf1fb91f3f62cc99e3c1f408ddac918739f6da733799e6e5"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.992.0/treehouse-linux-arm64"
        sha256 "4bf1cb87bdc63cdcfd00e86f9e1559e1f09b7fd5deb4dd1e72e8f78d2cf142be"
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
