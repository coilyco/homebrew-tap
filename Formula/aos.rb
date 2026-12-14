class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.869.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.869.0/aos-darwin-arm64"
    sha256 "7ad5e593094fb0f630e911e864941dd726dc3fa30bdb962a294ed1827c984d8a"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.869.0/aoscompose-darwin-arm64"
      sha256 "7ad5e593094fb0f630e911e864941dd726dc3fa30bdb962a294ed1827c984d8a"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.869.0/aosguard-darwin-arm64"
      sha256 "d9aa72a8eb36f2a4229e53c999108f8bc7d405cfd83e520247db9e6200b52516"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.869.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "6a4b8657c61f6ad47da419c15bf3f73c5069fbd5637a25ca1c4e5a9ead6a3ee7"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.869.0/aos-linux-amd64"
      sha256 "cb8bcf9007358d68e9f88e8ef50f609c5eed84bb0fbbac8ba87959dfcdeb2c0d"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.869.0/aoscompose-linux-amd64"
        sha256 "cb8bcf9007358d68e9f88e8ef50f609c5eed84bb0fbbac8ba87959dfcdeb2c0d"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.869.0/aosguard-linux-amd64"
        sha256 "6508df2fe615cd6b332078614748b7e3044f61a951dddfb6e4c0e27ba9b27ac9"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.869.0/treehouse-linux-amd64"
        sha256 "036fa0c2422856f7482c4d4d5a1051fe6127af64c2d05c8498a21eb70bd33731"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.869.0/aos-linux-arm64"
      sha256 "1c7e5309ecc9739377dee656ea68502949dd6793d6e17cdc494cea6804c56404"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.869.0/aoscompose-linux-arm64"
        sha256 "1c7e5309ecc9739377dee656ea68502949dd6793d6e17cdc494cea6804c56404"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.869.0/aosguard-linux-arm64"
        sha256 "a837f3a470f8f3649bb4f2161228efb98b9f681ebe21f53f7dd25d962461a815"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.869.0/treehouse-linux-arm64"
        sha256 "1da33537c1924c3c683358b65033e028ab756f66e94f55193ca2859ad74a8696"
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
