class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.768.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.768.0/aos-darwin-arm64"
    sha256 "92dbf5af24b7ac2b2f182f40ee9f806c06d1ff82e0cd490385da201d818bcc30"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.768.0/aoscompose-darwin-arm64"
      sha256 "92dbf5af24b7ac2b2f182f40ee9f806c06d1ff82e0cd490385da201d818bcc30"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.768.0/aosguard-darwin-arm64"
      sha256 "c1a34575e06ce7f2bb751a5eeb6e1208d29eddafb06bc84498bb2fdce62844ce"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.768.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "317382ae1f5ac44c4f16dbf84bdb6455d03fb95037c4c27e9c9010fba304fae5"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.768.0/aos-linux-amd64"
      sha256 "4fb4d55b75380b2231836599c9ececfef4e2e9195c18614679721abb9964fcef"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.768.0/aoscompose-linux-amd64"
        sha256 "4fb4d55b75380b2231836599c9ececfef4e2e9195c18614679721abb9964fcef"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.768.0/aosguard-linux-amd64"
        sha256 "23108d257e8579193666fe920388c511239c91c83127960f5513f290970937dd"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.768.0/treehouse-linux-amd64"
        sha256 "c6e9f64e304c6c5dca1c316feee3aa26764056c60fbb45f075f8ed4a7773977f"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.768.0/aos-linux-arm64"
      sha256 "f54cd0ae7be10f6188418a765da70f5c7e9d5632f38cb8f45f0e5e7d83189774"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.768.0/aoscompose-linux-arm64"
        sha256 "f54cd0ae7be10f6188418a765da70f5c7e9d5632f38cb8f45f0e5e7d83189774"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.768.0/aosguard-linux-arm64"
        sha256 "32037230becefaf4b66d23b8cad322ae9e770426e8b1ad8cdae4814ec388aab4"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.768.0/treehouse-linux-arm64"
        sha256 "0f4390047bf397a3731efa05a6bd4175d441c3504785f35905a2436780dda3ed"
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
