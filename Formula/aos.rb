class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1201.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1201.0/aos-darwin-arm64"
    sha256 "ade7c17f127f5f4f6a245f7a80cf13f9da71872be09a4ddeb5f9b5535e8a7faf"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1201.0/aoscompose-darwin-arm64"
      sha256 "ade7c17f127f5f4f6a245f7a80cf13f9da71872be09a4ddeb5f9b5535e8a7faf"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1201.0/aosguard-darwin-arm64"
      sha256 "e75387716846a2ffb7132dadfe07c28c420fed43ee6c67ba7df4ee2d350245f4"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1201.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "3b7600b272729a0bcca2b68d6cd98577e7c073134c76d4e97b08807036ceb5cc"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1201.0/aos-linux-amd64"
      sha256 "e2a938d3faabe85d2261dbbca356a5475a314b948c301706ce4813d297dfc705"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1201.0/aoscompose-linux-amd64"
        sha256 "e2a938d3faabe85d2261dbbca356a5475a314b948c301706ce4813d297dfc705"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1201.0/aosguard-linux-amd64"
        sha256 "1838d4eee14d9ce27559fdc9be0c1a6b4bc8f6054b6327e1a27035d4ae16c292"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1201.0/treehouse-linux-amd64"
        sha256 "99d01964fefa945241973e1d34106b370db3336c23f29bda376462ed7995d878"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1201.0/aos-linux-arm64"
      sha256 "432bfd2ce2c8ae8d805a5982da4159d57de5215025236e7ef180636dc8d32ca8"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1201.0/aoscompose-linux-arm64"
        sha256 "432bfd2ce2c8ae8d805a5982da4159d57de5215025236e7ef180636dc8d32ca8"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1201.0/aosguard-linux-arm64"
        sha256 "f7f05af65299a86dd8c8c3e8fef6f761277e8d66d8c58d35155033a977d8111b"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1201.0/treehouse-linux-arm64"
        sha256 "19e3bb532a1880c9d5764e79f467110c633fc938e7419edabfd2f1ce3c1506f7"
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
