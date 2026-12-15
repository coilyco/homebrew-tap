class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.935.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.935.0/aos-darwin-arm64"
    sha256 "541b064c6a6025d6c0375d70c3abb188e3190bdd0ea1f0e3a930e58df71dab0d"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.935.0/aoscompose-darwin-arm64"
      sha256 "541b064c6a6025d6c0375d70c3abb188e3190bdd0ea1f0e3a930e58df71dab0d"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.935.0/aosguard-darwin-arm64"
      sha256 "d2a706a4956693c21507c913f6b77a891c5a0b2855d59efd6769aa806ef2b1ec"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.935.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "d319352600e1510b519c05e29668610d5fe2d79248500e9072ff12adffc62ed4"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.935.0/aos-linux-amd64"
      sha256 "5ef03e90354e10506de38f7fbb4b2047c28d367c0e5ff57efad19214b997e461"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.935.0/aoscompose-linux-amd64"
        sha256 "5ef03e90354e10506de38f7fbb4b2047c28d367c0e5ff57efad19214b997e461"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.935.0/aosguard-linux-amd64"
        sha256 "de3d82acdbe0f32ffbcac5745f2924d23b024268804ca56255d9b1d3815b8cdf"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.935.0/treehouse-linux-amd64"
        sha256 "7f95609dbbe8549121375d19e3fea6c08235d2e5dd8b85c4afee6c275e239d15"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.935.0/aos-linux-arm64"
      sha256 "15b553e605bc966e8200a26c874ef27c7f1b3aa270ad9281e69048c53cebe4da"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.935.0/aoscompose-linux-arm64"
        sha256 "15b553e605bc966e8200a26c874ef27c7f1b3aa270ad9281e69048c53cebe4da"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.935.0/aosguard-linux-arm64"
        sha256 "a694cc72459422e4314c4a5326f0568881f9a737e89f87de45b4ec694cc9150c"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.935.0/treehouse-linux-arm64"
        sha256 "2c11ed7d1f20378d69b6144a9aa5284ec01238cbb3f40c42357073e7b9bb3fe0"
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
