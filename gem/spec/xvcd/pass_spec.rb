require 'xvcd/pass'

RSpec.describe Xvcd::Pass do
  let(:pass) { described_class.new(4321) }

  it 'makes a long random token' do
    expect(pass.token.size).to be >= 43
    expect(described_class.new(4321).token).not_to eq pass.token
  end

  it 'swaps the right token one time for a cookie' do
    cookie = pass.swap(pass.token)
    expect(cookie).to start_with 'xvcd_guide_4321='
    expect(cookie).to include 'HttpOnly', 'SameSite=Strict'
    expect(pass.swap(pass.token)).to be_nil
  end

  it 'refuses a wrong or missing token' do
    expect(pass.swap('nope')).to be_nil
    expect(pass.swap(nil)).to be_nil
  end

  it 'makes a key apart from the token and keeps only that key' do
    expect(pass.key.size).to be >= 43
    expect(pass.key).not_to eq pass.token
    expect(pass.keyed?(pass.key)).to be true
    expect(pass.keyed?(pass.token)).to be false
    expect(pass.keyed?(nil)).to be false
  end

  it 'voids an older unused token after a renewal' do
    old = pass.token
    pass.renew
    expect(pass.swap(old)).to be_nil
  end

  it 'lets the renewed token work one time' do
    fresh = pass.renew
    expect(pass.swap(fresh)).to start_with 'xvcd_guide_4321='
    expect(pass.swap(fresh)).to be_nil
  end

  it 'keeps a cookie that was swapped before the renewal' do
    cookie = pass.swap(pass.token)[/\A[^;]+/]
    pass.renew
    expect(pass.holds?(cookie)).to be true
  end

  it 'holds only the cookie that was swapped' do
    cookie = pass.swap(pass.token)[/\A[^;]+/]
    expect(pass.holds?(cookie)).to be true
    expect(pass.holds?("other=#{cookie.split('=', 2).last}")).to be false
    expect(pass.holds?(nil)).to be false
  end
end
