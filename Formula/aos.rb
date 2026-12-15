class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.954.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.954.0/aos-darwin-arm64"
    sha256 "4c3530b1aa9bd23b6f8225c24f4b8cb37e85777e720d1e7cdafea366ee682a1b"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.954.0/aoscompose-darwin-arm64"
      sha256 "4c3530b1aa9bd23b6f8225c24f4b8cb37e85777e720d1e7cdafea366ee682a1b"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.954.0/aosguard-darwin-arm64"
      sha256 "224503bd5241a0aadebdaeb95f4e8e9ebc0ce89f2c9af8aa980f308a608665a0"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.954.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "8883a3cfeaf08ebb96ee045519da3b98ee00ea594dea1f466eb026670e0c7270"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.954.0/aos-linux-amd64"
      sha256 "443b6f9f168fab8d28cbcc005bd9cce3cfffea7f5e42e20af680ba06d7560c86"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.954.0/aoscompose-linux-amd64"
        sha256 "443b6f9f168fab8d28cbcc005bd9cce3cfffea7f5e42e20af680ba06d7560c86"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.954.0/aosguard-linux-amd64"
        sha256 "334119a158f1edac38e6e99a74331b945fba75c54bddcb4259cab07df411f8ae"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.954.0/treehouse-linux-amd64"
        sha256 "1b96510dbd04709f29a3d99fb51f6bd9dd212cb2620952ac875aec0569ae6070"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.954.0/aos-linux-arm64"
      sha256 "a8738ffaa352d574e2238a047b2698336745a727fdeb09aaa5f18fff48c82e25"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.954.0/aoscompose-linux-arm64"
        sha256 "a8738ffaa352d574e2238a047b2698336745a727fdeb09aaa5f18fff48c82e25"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.954.0/aosguard-linux-arm64"
        sha256 "c067e514f68db5b898345bd9935841b7f17a5158336e86b85983f95606e5dcfc"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.954.0/treehouse-linux-arm64"
        sha256 "b3e889f92e51c8ee7258d81259f15b0fa24c1b1d18b5c11b413a72b381867330"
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
