class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1116.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1116.0/aos-darwin-arm64"
    sha256 "fb7989d807b8f4121241e67fadbe401a574764f69636ed422caeac24174c9ab3"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1116.0/aoscompose-darwin-arm64"
      sha256 "fb7989d807b8f4121241e67fadbe401a574764f69636ed422caeac24174c9ab3"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1116.0/aosguard-darwin-arm64"
      sha256 "2d90318206ae44c5b244cae991a3a17d773e6b912313f806bf464a45395c7f27"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1116.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "b9b6302029c3325db0c85197655f0c402233c2602863aba15b4d9b7eb259b83e"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1116.0/aos-linux-amd64"
      sha256 "034672accfc8c3c49ed61c1b4ea68a9f7f4adb7a1eeeb0a345b5d11e6933a86a"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1116.0/aoscompose-linux-amd64"
        sha256 "034672accfc8c3c49ed61c1b4ea68a9f7f4adb7a1eeeb0a345b5d11e6933a86a"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1116.0/aosguard-linux-amd64"
        sha256 "077f248be2b19d9db819baba4a0f9df05d49858a5d1ddb29e3171ab618afcc7b"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1116.0/treehouse-linux-amd64"
        sha256 "bd39ba103a7c400044565617390347eb74595bc33568bd457bb7032baad0f42c"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1116.0/aos-linux-arm64"
      sha256 "e92665c272063dd55f5508317a2ca8a64e76e47e95598a59bfa4963cafd1cc95"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1116.0/aoscompose-linux-arm64"
        sha256 "e92665c272063dd55f5508317a2ca8a64e76e47e95598a59bfa4963cafd1cc95"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1116.0/aosguard-linux-arm64"
        sha256 "544cd187a1489936027f80cbaf9cb759f0fb5509d65c5143966af1ac16600660"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1116.0/treehouse-linux-arm64"
        sha256 "b252b2a7a8e43697cec32f6014640c38b1432afeb18ea570522fa7f89c369fdb"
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
