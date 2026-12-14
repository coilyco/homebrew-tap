class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.896.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.896.0/aos-darwin-arm64"
    sha256 "52100086fe84890326971eccb51bc3ec609c6a6313870e0f2763289b9b8ffbde"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.896.0/aoscompose-darwin-arm64"
      sha256 "52100086fe84890326971eccb51bc3ec609c6a6313870e0f2763289b9b8ffbde"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.896.0/aosguard-darwin-arm64"
      sha256 "0d3982bfaa29214ee42a6fdafe34d93a0b326da54c43b30c1e838c20eff79906"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.896.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "de268bb7727868cbc34c172bfd49db51386ab41c6048f608a8336c26a83bc655"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.896.0/aos-linux-amd64"
      sha256 "dd4ffca00744cfdd70c8f951f1682dd547680166be90907a8140e3ea3960c54f"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.896.0/aoscompose-linux-amd64"
        sha256 "dd4ffca00744cfdd70c8f951f1682dd547680166be90907a8140e3ea3960c54f"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.896.0/aosguard-linux-amd64"
        sha256 "b9321dd4363bec04769f700522c084dc2787656f8bd31c16d3dc0e6ae02e8b00"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.896.0/treehouse-linux-amd64"
        sha256 "911d2804492c8ddfee6a026adce6c48810a306f2b145572950d1e7b6b6fa6e2c"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.896.0/aos-linux-arm64"
      sha256 "8de86642c9f391cf4286bc865ed4e889e1fbe9f60916c271a074b0508155bfc3"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.896.0/aoscompose-linux-arm64"
        sha256 "8de86642c9f391cf4286bc865ed4e889e1fbe9f60916c271a074b0508155bfc3"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.896.0/aosguard-linux-arm64"
        sha256 "eda7617ea06c1aea6cc4ea93c0f0b4a8a00a4e1ab18cc19593385cc93be061a0"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.896.0/treehouse-linux-arm64"
        sha256 "7f9c596b8afa13a070d240b9ebd173c05854c7259c5912eee15a38b0971acfbb"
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
