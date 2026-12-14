class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.903.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.903.0/aos-darwin-arm64"
    sha256 "9ae33c1128c4b004e291f72c3af3fef7857c53f902f818fb6fea09ad21a7cae5"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.903.0/aoscompose-darwin-arm64"
      sha256 "9ae33c1128c4b004e291f72c3af3fef7857c53f902f818fb6fea09ad21a7cae5"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.903.0/aosguard-darwin-arm64"
      sha256 "5f1afe1d96c43320f122b1bb4d177c667cb78a4dca3bbcf86a3be1d4c124e778"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.903.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "b0023c3aaed8d2ff718c937f504e12c75a13baf5c4df4a95572edc24f78b7c65"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.903.0/aos-linux-amd64"
      sha256 "cb6993b0619360d1fd694a6e8084284bcb9f19b7fd07e5817f6f02e8cd754467"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.903.0/aoscompose-linux-amd64"
        sha256 "cb6993b0619360d1fd694a6e8084284bcb9f19b7fd07e5817f6f02e8cd754467"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.903.0/aosguard-linux-amd64"
        sha256 "a8cda9df4f71f9149f079e9783900a64d6d9a99059acdb9e53f49e4d5fa69159"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.903.0/treehouse-linux-amd64"
        sha256 "06c0646c78ce82ba205497697dde654ca738707be189a402bc520368df6f0e00"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.903.0/aos-linux-arm64"
      sha256 "995e4e393acbfd085f3e20830a0f251ec8c8850bdb335378d27d70e0c08c3971"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.903.0/aoscompose-linux-arm64"
        sha256 "995e4e393acbfd085f3e20830a0f251ec8c8850bdb335378d27d70e0c08c3971"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.903.0/aosguard-linux-arm64"
        sha256 "fda323bd1238c6be0de091df75922a30951d957fcc79574f7f061cf0c8827b25"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.903.0/treehouse-linux-arm64"
        sha256 "f4cd145f0d8e0761c070552ffe2d40417b295d4d7624f0fd1cb20577e67af602"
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
