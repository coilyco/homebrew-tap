class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1176.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1176.0/aos-darwin-arm64"
    sha256 "45fea834cd08c3a216a795cdaa631f3fc7f00203f4fa1ccd9b72d8a889a38e86"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1176.0/aoscompose-darwin-arm64"
      sha256 "45fea834cd08c3a216a795cdaa631f3fc7f00203f4fa1ccd9b72d8a889a38e86"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1176.0/aosguard-darwin-arm64"
      sha256 "14606609b3b79b4205a59d8ba33524ec7b117949c99280ff6c78bf3a0de5f9b5"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1176.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "f9a675891540646a29c30f8a590c48e744bc664e79852127c2c6741a2bba45ea"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1176.0/aos-linux-amd64"
      sha256 "465e1af34f221166551e5a7ce640cabcadc6815a2685411a3b1ba4a1c2694da3"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1176.0/aoscompose-linux-amd64"
        sha256 "465e1af34f221166551e5a7ce640cabcadc6815a2685411a3b1ba4a1c2694da3"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1176.0/aosguard-linux-amd64"
        sha256 "bfcf15a10cd9ea7e90f359f94f7ed22450de7e0d026b2816e876fde9cdf33c62"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1176.0/treehouse-linux-amd64"
        sha256 "f5824ec14239503176fedd1f62216d407868acb35eb41187c41c1639646a54d9"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1176.0/aos-linux-arm64"
      sha256 "750c637295392b4ba9fd26e74f3e4afbecb482ec6dd307400f799b778cf13d6f"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1176.0/aoscompose-linux-arm64"
        sha256 "750c637295392b4ba9fd26e74f3e4afbecb482ec6dd307400f799b778cf13d6f"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1176.0/aosguard-linux-arm64"
        sha256 "bd98b62b700b84bab775a18d89b790d48757bdb0563a187ed8bad40e44efe0c2"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1176.0/treehouse-linux-arm64"
        sha256 "6c813ea5bd717999af0fa45c674be66182d7b77fb59b69983f85f562e5978abe"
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
