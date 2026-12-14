class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.852.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.852.0/aos-darwin-arm64"
    sha256 "8a4779c27274da8df07bbb8d01826c8a61eff542659c3db638014b445fb19c59"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.852.0/aoscompose-darwin-arm64"
      sha256 "8a4779c27274da8df07bbb8d01826c8a61eff542659c3db638014b445fb19c59"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.852.0/aosguard-darwin-arm64"
      sha256 "755b1fb7536fc3839a4109bf85b499254d66ee8b5b8290160883ebd1b548ae2c"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.852.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "3d8c037c17bdee2a6624eb81ba53826e22437101b1bbc2a63dd1905d85f0e9a3"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.852.0/aos-linux-amd64"
      sha256 "0e6a35ecc8a2c912409c17e54127192f1d6c16d094d3a3f842a98b0c6866027a"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.852.0/aoscompose-linux-amd64"
        sha256 "0e6a35ecc8a2c912409c17e54127192f1d6c16d094d3a3f842a98b0c6866027a"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.852.0/aosguard-linux-amd64"
        sha256 "46f6aff0377f58a7feb15d67085790f6b9acd2cf2e8822463d3f620b57157133"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.852.0/treehouse-linux-amd64"
        sha256 "0513124d745d947b2a9ae6d4bf2d08635286e90e30b509ab6a40cb6dd7fa6284"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.852.0/aos-linux-arm64"
      sha256 "3657b916fd42506c4e06b0857334bbd6a8e12db22df43aafb4d40f538d2d542f"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.852.0/aoscompose-linux-arm64"
        sha256 "3657b916fd42506c4e06b0857334bbd6a8e12db22df43aafb4d40f538d2d542f"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.852.0/aosguard-linux-arm64"
        sha256 "8174ea5013f55ccb8c54ad267e0c1d621dd5cf6ef35f8af701ab9ff90076d3c9"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.852.0/treehouse-linux-arm64"
        sha256 "e7dc44075dbe46bfe3b6dcdc31b28350e6612994c3b424a375b895fe65135595"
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
