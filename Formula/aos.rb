class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.856.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.856.0/aos-darwin-arm64"
    sha256 "cd9834a4b1f2f6a1f6806df860e92b3733da8d7ff64e5a8aa0d42f234bb5066c"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.856.0/aoscompose-darwin-arm64"
      sha256 "cd9834a4b1f2f6a1f6806df860e92b3733da8d7ff64e5a8aa0d42f234bb5066c"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.856.0/aosguard-darwin-arm64"
      sha256 "835be5a09a319800db044107952a207261317f7c8546a55375bea86d09d3f905"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.856.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "225460e4b4fcb62ad47a3c797140a1b91e36ab5bce817b322b75f373b79e1e92"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.856.0/aos-linux-amd64"
      sha256 "588c14d6b9b9c66d094f0e33970e1cbaaa8a61f9da273e8e297559ba50890c7f"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.856.0/aoscompose-linux-amd64"
        sha256 "588c14d6b9b9c66d094f0e33970e1cbaaa8a61f9da273e8e297559ba50890c7f"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.856.0/aosguard-linux-amd64"
        sha256 "58dad9e175985c8c34294a1c0cea2546e02d697ce0c695bfa7143c79f76e77a6"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.856.0/treehouse-linux-amd64"
        sha256 "f3a7b22525a17777843ddbbc421b861e0cb695b1d730a8dc2d86109420049b76"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.856.0/aos-linux-arm64"
      sha256 "7e348d00c7c57657883a996d526765d41af17ea62f5fa5799ae0257c905b3975"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.856.0/aoscompose-linux-arm64"
        sha256 "7e348d00c7c57657883a996d526765d41af17ea62f5fa5799ae0257c905b3975"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.856.0/aosguard-linux-arm64"
        sha256 "8f0d74c2024fa8498f9746e3290fe0746e4d2b83f57f139705726a6a60eb44c3"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.856.0/treehouse-linux-arm64"
        sha256 "df38c932b3304ab26eaa3ef05b7792239a7943283d74653ed38b3ca1d3478968"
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
